package com.uptime.modules.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.*;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class SignupRequest {
    @NotBlank
    private String phone;
    @NotBlank
    private String otp;
    @NotBlank
    private String fullName;
    private String email;
    @Pattern(regexp = "(?i)^(OWNER|TECHNICIAN)$", message = "userType must be OWNER or TECHNICIAN")
    private String userType = "OWNER";
    private String industryPreference = "INDUSTRIAL";
    private LocalDate dateOfBirth;
}
