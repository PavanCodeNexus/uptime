package com.uptime.modules.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class OTPVerifyRequest {
    @NotBlank
    private String phone;
    @NotBlank
    private String otp;
    private String purpose = "LOGIN";
    @Pattern(regexp = "(?i)^(OWNER|TECHNICIAN)$", message = "userType must be OWNER or TECHNICIAN")
    private String userType = "OWNER";
}
