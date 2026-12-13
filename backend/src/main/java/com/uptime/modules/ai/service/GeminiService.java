package com.uptime.modules.ai.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class GeminiService {

    private final PromptManager promptManager;

    @Value("${uptime.ai.gemini-api-key:}")
    private String geminiApiKey;

    @Value("${uptime.ai.gemini-model:gemini-3.8-flash}")
    private String geminiModel;

    private final ObjectMapper objectMapper = new ObjectMapper();
    private volatile HttpClient httpClient;

    public Map<String, Object> chatTriage(Map<String, Object> input) {
        String message = String.valueOf(input.getOrDefault("message", ""));
        String industry = String.valueOf(input.getOrDefault("industry", "INDUSTRIAL"));
        int turn = (int) parseNumber(input.get("turn"), 1);
        String sessionId = String.valueOf(input.getOrDefault("sessionId", "triage-" + System.currentTimeMillis()));

        if (turn >= 2 || message.length() > 80) {
            Map<String, Object> diag = diagnoseFault(Map.of(
                    "industry", industry,
                    "description", message,
                    "attachments", input.getOrDefault("attachments", List.of())
            ));
            Map<String, Object> res = new LinkedHashMap<>(diag);
            res.put("sessionId", sessionId);
            res.put("turn", turn);
            res.put("readyToBook", true);
            res.put("assistantReply", "Based on your details, likely cause: " + diag.get("predictedCause")
                    + ". You can now Book a Technician or Start a ₹199 Video Consultation.");
            res.put("followUpQuestion", null);
            return res;
        }

        String nextQ = "INDUSTRIAL".equalsIgnoreCase(industry)
                ? "Is the machine still running, and do you notice any burning smell, smoke, or breaker trips?"
                : "AUTOMOTIVE".equalsIgnoreCase(industry)
                    ? "Does the warning light stay solid or flash, and is there unusual vibration or fluid leak?"
                    : "Does the unit power on at all, and are any error codes or burnt odors present?";

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("sessionId", sessionId);
        res.put("turn", turn);
        res.put("readyToBook", false);
        res.put("assistantReply", nextQ);
        res.put("followUpQuestion", nextQ);
        res.put("fallbackUsed", false);
        return res;
    }

    public Map<String, Object> diagnoseFault(Map<String, Object> input) {
        String description = String.valueOf(input.getOrDefault("description", "Unknown fault"));
        String industry = String.valueOf(input.getOrDefault("industry", "AUTOMOTIVE"));
        if (description.length() > 2000) description = description.substring(0, 2000);

        List<Map<String, Object>> attachments = extractAttachments(input.get("attachments"));

        if (geminiApiKey != null && !geminiApiKey.isBlank()) {
            try {
                String prompt = promptManager.loadPrompt("fault_triage_v1.txt")
                        + "\n\nIndustry: " + industry + "\nFault description: " + description
                        + (attachments.isEmpty() ? "" : "\nAttached media files: " + attachments.size());
                String raw = attachments.isEmpty() ? callGemini(prompt) : callGeminiMultimodal(prompt, attachments);
                JsonNode d = objectMapper.readTree(stripFences(raw));
                double conf = d.path("confidence").asDouble(0.8);
                Map<String, Object> res = new LinkedHashMap<>();
                boolean diy = d.path("diyPossible").asBoolean(false);
                res.put("industry", industry);
                res.put("faultCategory", d.path("faultCategory").asText(""));
                res.put("predictedCause", d.path("diagnosisText").asText(""));
                res.put("confidenceScore", conf <= 1.0 ? Math.round(conf * 1000) / 10.0 : conf);
                res.put("severity", d.path("urgency").asText("MEDIUM"));
                res.put("diyPossible", diy);
                res.put("estimatedCostMin", d.path("estimatedCostMin").asDouble(0));
                res.put("estimatedCostMax", d.path("estimatedCostMax").asDouble(0));
                res.put("estimatedDurationMin", 45);
                res.put("recommendedPath", diy ? "AI_COPILOT" : "FIELD_TECH");
                res.put("skillTags", objectMapper.convertValue(d.path("skillTags"), List.class));
                List<String> solutions = d.path("recommendedSolutions").isArray()
                        ? objectMapper.convertValue(d.path("recommendedSolutions"), List.class)
                        : buildFallbackSolutions(industry);
                res.put("recommendedSolutions", solutions);
                res.put("safetyWarnings", objectMapper.convertValue(d.path("safetyWarnings"), List.class));
                res.put("analyzedMediaCount", attachments.size());
                res.put("fallbackUsed", false);
                return res;
            } catch (Exception e) {
                log.warn("Gemini diagnosis failed, using fallback: {}", e.getClass().getSimpleName());
            }
        }

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("industry", industry);
        res.put("predictedCause", "Primary Relay / Sensor Fault (" + description + ")");
        res.put("confidenceScore", attachments.isEmpty() ? 86.5 : 91.2);
        res.put("severity", "MEDIUM");
        res.put("diyPossible", true);
        res.put("estimatedDurationMin", 45);
        res.put("estimatedCostMin", 450);
        res.put("estimatedCostMax", 1200);
        res.put("recommendedPath", "AI_COPILOT");
        res.put("recommendedSolutions", buildFallbackSolutions(industry));
        res.put("safetyWarnings", List.of("Disconnect battery or isolate main breaker before touching terminals"));
        res.put("analyzedMediaCount", attachments.size());
        res.put("fallbackUsed", true);
        return res;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> extractAttachments(Object rawAttachments) {
        if (!(rawAttachments instanceof List<?> list) || list.isEmpty()) {
            return List.of();
        }
        java.util.ArrayList<Map<String, Object>> valid = new java.util.ArrayList<>();
        for (Object item : list) {
            if (valid.size() >= 6) break;
            if (!(item instanceof Map<?, ?> map)) continue;
            Object mimeObj = map.get("mimeType");
            Object dataObj = map.get("dataBase64");
            if (mimeObj == null || dataObj == null) continue;
            String mime = String.valueOf(mimeObj).trim();
            String data = String.valueOf(dataObj).trim();
            if (data.contains(",")) {
                data = data.substring(data.indexOf(',') + 1);
            }
            if (mime.isBlank() || data.isBlank() || data.length() > 20_000_000) continue;
            String blockType = mime.startsWith("image/") ? "image"
                    : mime.startsWith("audio/") ? "audio"
                    : mime.startsWith("video/") ? "video" : null;
            if (blockType == null) continue;
            Map<String, Object> block = new LinkedHashMap<>();
            block.put("type", blockType);
            block.put("data", data);
            block.put("mime_type", mime);
            valid.add(block);
        }
        return valid;
    }

    private List<String> buildFallbackSolutions(String industry) {
        if ("INDUSTRIAL".equalsIgnoreCase(industry)) {
            return List.of(
                    "Perform 415V Lockout/Tagout (LOTO) and verify 0V across main terminals with a CAT IV meter.",
                    "Inspect drive belt tension, spindle bearing play, and thermal overload trip flags.",
                    "Clean oxidized contactor terminals or schedule an L3 industrial specialist for calibrated replacement."
            );
        }
        if ("ELECTRONICS".equalsIgnoreCase(industry)) {
            return List.of(
                    "Switch critical server/load to Maintenance Bypass before isolating UPS battery strings.",
                    "Check DC bus capacitor swelling, cooling fan airflow, and input surge breaker continuity.",
                    "Book a certified power electronics engineer for ESR testing and board-level repair."
            );
        }
        return List.of(
                "Park safely, engage hazard lights, and switch ignition OFF before checking battery/fuse terminals.",
                "Scan OBD-II / ECU fault codes and inspect wiring harness connectors for moisture or loose pins.",
                "Dispatch a nearby certified mobile mechanic if injector, alternator, or brake hardware replacement is required."
        );
    }

    /** Calls the Gemini Interactions REST API and returns the model's text output. */
    private String callGemini(String prompt) throws Exception {
        String body = objectMapper.writeValueAsString(Map.of("model", geminiModel, "input", prompt));
        return sendInteractionRequest(body);
    }

    /** Calls the Gemini Interactions REST API with text + inline image/audio/video parts. */
    private String callGeminiMultimodal(String prompt, List<Map<String, Object>> mediaBlocks) throws Exception {
        java.util.ArrayList<Map<String, Object>> parts = new java.util.ArrayList<>();
        parts.add(Map.of("type", "text", "text", prompt));
        parts.addAll(mediaBlocks);
        String body = objectMapper.writeValueAsString(Map.of("model", geminiModel, "input", parts));
        return sendInteractionRequest(body);
    }

    private String sendInteractionRequest(String body) throws Exception {
        HttpRequest req = HttpRequest.newBuilder(URI.create("https://generativelanguage.googleapis.com/v1beta/interactions"))
                .timeout(Duration.ofSeconds(60))
                .header("x-goog-api-key", geminiApiKey)
                .header("api-revision", "2026-05-20")
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build();
        HttpResponse<String> resp = getHttpClient().send(req, HttpResponse.BodyHandlers.ofString());
        if (resp.statusCode() / 100 != 2) throw new IllegalStateException("Gemini HTTP " + resp.statusCode());
        for (JsonNode step : objectMapper.readTree(resp.body()).path("steps")) {
            if ("model_output".equals(step.path("type").asText())) {
                return step.path("content").path(0).path("text").asText();
            }
        }
        throw new IllegalStateException("Gemini returned no model_output");
    }

    private HttpClient getHttpClient() {
        if (httpClient == null) {
            synchronized (this) {
                if (httpClient == null) {
                    httpClient = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(15)).build();
                }
            }
        }
        return httpClient;
    }

    private static String stripFences(String s) {
        return s.replaceAll("(?s)^\\s*```(?:json)?\\s*|\\s*```\\s*$", "").trim();
    }
    public Map<String, Object> analyzeSound(Map<String, Object> input) {
        String description = String.valueOf(input.getOrDefault("description", "Abnormal motor hum and vibration"));
        Object freqObj = input.getOrDefault("dominantFrequencyHz", 1420);
        int dominantHz = (freqObj instanceof Number) ? ((Number) freqObj).intValue() : 1420;

        if (geminiApiKey != null && !geminiApiKey.isBlank()) {
            try {
                String prompt = promptManager.loadPrompt("sound_analysis_v1.txt")
                        + "\n\nDominant Frequency: " + dominantHz + " Hz\nAudio / Spectrogram Observations: " + description;
                JsonNode d = objectMapper.readTree(stripFences(callGemini(prompt)));
                double conf = d.path("confidence").asDouble(0.85);

                Map<String, Object> res = new LinkedHashMap<>();
                res.put("dominantFrequencyHz", dominantHz);
                res.put("faultType", d.path("faultType").asText("Bearing Failure"));
                res.put("harmonicPattern", d.path("frequencyAnomaly").asText("HARMONIC_PEAK_AT_" + dominantHz + "_HZ"));
                res.put("anomalyScore", Math.round(conf * 1000) / 10.0);
                res.put("diagnosis", d.path("description").asText("Acoustic harmonic anomaly detected"));
                res.put("confidenceScore", conf <= 1.0 ? Math.round(conf * 1000) / 10.0 : conf);
                res.put("severity", d.path("severity").asText("MEDIUM"));
                res.put("recommendedAction", d.path("recommendedAction").asText("Inspect bearings and dynamic balance within 7 days"));
                res.put("fallbackUsed", false);
                return res;
            } catch (Exception e) {
                log.warn("Gemini sound analysis failed, using fallback: {}", e.getClass().getSimpleName());
            }
        }

        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("dominantFrequencyHz", dominantHz);
        fallback.put("faultType", "Bearing Failure");
        fallback.put("harmonicPattern", "BEARING_WEAR_SIGNATURE");
        fallback.put("anomalyScore", 78.4);
        fallback.put("diagnosis", "Early-stage alternator or spindle bearing wear detected");
        fallback.put("confidenceScore", 82.0);
        fallback.put("severity", "MEDIUM");
        fallback.put("recommendedAction", "Schedule preventive bearing replacement within 7 days");
        fallback.put("fallbackUsed", true);
        return fallback;
    }

    public Map<String, Object> getCopilotStep(Long jobId, int stepNumber) {
        if (geminiApiKey != null && !geminiApiKey.isBlank()) {
            try {
                String prompt = promptManager.loadPrompt("copilot_step_v1.txt")
                        + "\n\nJob ID: " + jobId + "\nCurrent Step Number: " + stepNumber
                        + "\nProvide details specifically for step " + stepNumber + " in a safe diagnostic and repair procedure.";
                JsonNode root = objectMapper.readTree(stripFences(callGemini(prompt)));
                JsonNode step = root.path("steps").isArray() && root.path("steps").size() > 0
                        ? root.path("steps").get(0) : root;

                Map<String, Object> res = new LinkedHashMap<>();
                res.put("jobId", jobId);
                res.put("stepNumber", stepNumber);
                res.put("title", step.path("title").asText("Step " + stepNumber + ": Guided Visual & Safety Isolation"));
                res.put("instruction", step.path("instruction").asText("Ensure machine is isolated and inspect connections."));
                res.put("safetyWarning", step.path("safetyWarning").asText("Never touch live electrical terminals or moving parts."));
                res.put("toolNeeded", step.path("toolNeeded").asText("Multimeter, Insulated Hand Tools"));
                res.put("expectedResult", step.path("expectedResult").asText("Zero energy state verified"));
                res.put("canResolveNow", stepNumber >= 2);
                res.put("suggestEscalationToVideo", stepNumber >= 3);
                res.put("fallbackUsed", false);
                return res;
            } catch (Exception e) {
                log.warn("Gemini copilot step failed, using fallback: {}", e.getClass().getSimpleName());
            }
        }

        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("jobId", jobId);
        fallback.put("stepNumber", stepNumber);
        fallback.put("title", "Step " + stepNumber + ": Safety Isolation & Visual Check");
        fallback.put("instruction", "Ensure machine/ignition is switched OFF. Inspect fuse/breaker terminal for oxidation or loose contact.");
        fallback.put("safetyWarning", "Never touch high-voltage or hot manifold components with bare hands.");
        fallback.put("toolNeeded", "Multimeter, Insulated Screwdriver");
        fallback.put("expectedResult", "Main breaker OFF and zero voltage confirmed.");
        fallback.put("canResolveNow", stepNumber >= 2);
        fallback.put("suggestEscalationToVideo", stepNumber >= 3);
        fallback.put("fallbackUsed", true);
        return fallback;
    }

    public Map<String, Object> negotiatePrice(Map<String, Object> input) {
        double quotedPrice = parseNumber(input.get("quotedPrice"), 1800.0);
        double ownerOffer = parseNumber(input.get("ownerOffer"), Math.round(quotedPrice * 0.8));
        double estMin = parseNumber(input.get("estimatedCostMin"), Math.round(quotedPrice * 0.72));
        double estMax = parseNumber(input.get("estimatedCostMax"), Math.round(quotedPrice * 1.1));
        int round = (int) parseNumber(input.get("round"), 1);
        String faultCategory = String.valueOf(input.getOrDefault("faultCategory", "Spindle / Alternator Bearing Replacement"));
        String city = String.valueOf(input.getOrDefault("city", "Bengaluru"));

        if (geminiApiKey != null && !geminiApiKey.isBlank()) {
            try {
                String prompt = promptManager.loadPrompt("negotiation_v1.txt")
                        + "\n\nFault Category: " + faultCategory
                        + "\nLocation / Market: " + city
                        + "\nAI Estimated Fair Range: Rs. " + estMin + " - Rs. " + estMax
                        + "\nTechnician Quoted Price: Rs. " + quotedPrice
                        + "\nOwner Proposed Offer: Rs. " + ownerOffer
                        + "\nNegotiation Round: " + round;
                JsonNode d = objectMapper.readTree(stripFences(callGemini(prompt)));

                double suggested = d.path("suggestedCounterOffer").asDouble(Math.round((quotedPrice + ownerOffer) / 2.0));
                double fairMin = d.path("minFairPrice").asDouble(estMin);
                double fairMax = d.path("maxFairPrice").asDouble(estMax);
                boolean converged = Math.abs(quotedPrice - ownerOffer) <= Math.max(100.0, quotedPrice * 0.05) || ownerOffer >= suggested;

                Map<String, Object> res = new LinkedHashMap<>();
                res.put("quotedPrice", quotedPrice);
                res.put("ownerOffer", ownerOffer);
                res.put("fairPriceMin", fairMin);
                res.put("fairPriceMax", fairMax);
                res.put("recommendedCounterOffer", suggested);
                res.put("mediatedPrice", suggested);
                res.put("verdict", d.path("verdict").asText(converged ? "AGREED" : "SLIGHTLY_HIGH"));
                res.put("status", converged ? "CONVERGED" : "MEDIATING");
                res.put("round", round);
                res.put("ownerSavings", Math.max(0, Math.round(quotedPrice - suggested)));
                res.put("mediatorMessage", d.path("mediatorMessage").asText(
                        "AI Mediator proposes Rs. " + Math.round(suggested) + " to balance OEM parts cost with standard " + city + " labour rates."));
                res.put("rationale", d.path("marketContext").asText("Based on standard OEM labor and spare part rates in " + city));
                res.put("fallbackUsed", false);
                return res;
            } catch (Exception e) {
                log.warn("Gemini negotiate failed, using fallback: {}", e.getClass().getSimpleName());
            }
        }

        double fairMid = Math.round((estMin + estMax) / 2.0);
        double blended = Math.round((quotedPrice * 0.45) + (ownerOffer * 0.35) + (fairMid * 0.20));
        double mediated = Math.max(estMin, Math.min(quotedPrice, blended));
        boolean converged = ownerOffer >= mediated || Math.abs(quotedPrice - ownerOffer) <= Math.max(150.0, quotedPrice * 0.05);
        String verdict = ownerOffer < estMin * 0.85 ? "BELOW_MARKET"
                : converged ? "AGREED"
                : quotedPrice > estMax * 1.15 ? "OVERPRICED"
                : "SLIGHTLY_HIGH";

        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("quotedPrice", quotedPrice);
        fallback.put("ownerOffer", ownerOffer);
        fallback.put("fairPriceMin", Math.round(estMin));
        fallback.put("fairPriceMax", Math.round(estMax));
        fallback.put("recommendedCounterOffer", mediated);
        fallback.put("mediatedPrice", mediated);
        fallback.put("verdict", verdict);
        fallback.put("status", converged ? "CONVERGED" : "MEDIATING");
        fallback.put("round", round);
        fallback.put("ownerSavings", Math.max(0, Math.round(quotedPrice - mediated)));
        fallback.put("mediatorMessage", converged
                ? "Both parties are aligned near Rs. " + Math.round(mediated) + ". Ready to lock escrow."
                : "As neutral mediator, I recommend splitting the gap at Rs. " + Math.round(mediated)
                  + " (fair benchmark Rs. " + Math.round(estMin) + "–" + Math.round(estMax) + "), saving the owner Rs. "
                  + Math.max(0, Math.round(quotedPrice - mediated)) + " while protecting technician margin.");
        fallback.put("rationale", "Based on regional labor benchmarks in " + city + " and OEM part catalog pricing.");
        fallback.put("fallbackUsed", true);
        return fallback;
    }

    private static double parseNumber(Object val, double fallback) {
        if (val instanceof Number n) return n.doubleValue();
        if (val != null) {
            try { return Double.parseDouble(String.valueOf(val)); } catch (NumberFormatException ignored) {}
        }
        return fallback;
    }

    public Map<String, Object> translateText(Map<String, String> input) {
        String text = input.getOrDefault("text", "");
        String targetLang = input.getOrDefault("targetLanguage", "hi");

        if (geminiApiKey != null && !geminiApiKey.isBlank() && !text.isBlank()) {
            try {
                String prompt = promptManager.loadPrompt("translation_v1.txt")
                        + "\n\nTarget Language Code: " + targetLang
                        + "\nText to translate:\n" + text;
                JsonNode d = objectMapper.readTree(stripFences(callGemini(prompt)));

                Map<String, Object> res = new LinkedHashMap<>();
                res.put("originalText", text);
                res.put("targetLanguage", targetLang);
                res.put("detectedSourceLanguage", d.path("detectedSourceLanguage").asText("en"));
                res.put("translatedText", d.path("translatedText").asText(text));
                res.put("fallbackUsed", false);
                return res;
            } catch (Exception e) {
                log.warn("Gemini translation failed, using fallback: {}", e.getClass().getSimpleName());
            }
        }

        Map<String, Object> fallback = new LinkedHashMap<>();
        fallback.put("originalText", text);
        fallback.put("targetLanguage", targetLang);
        fallback.put("detectedSourceLanguage", "en");
        fallback.put("translatedText", "[" + targetLang.toUpperCase() + "] " + text);
        fallback.put("fallbackUsed", true);
        return fallback;
    }
}