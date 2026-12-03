package app.form.catalog;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;

record ClaimDraft(
        @NotBlank @Size(max = 64) @Pattern(regexp = CatalogInput.KEY_PATTERN) String configuration,
        @NotBlank @Size(max = 64) @Pattern(regexp = CatalogInput.KEY_PATTERN) String revision,
        @NotBlank @Size(max = 64) @Pattern(regexp = CatalogInput.KEY_PATTERN) String attribute,
        @NotBlank @Size(max = 64) @Pattern(regexp = CatalogInput.KEY_PATTERN) String source,
        @Min(1) @Max(32767) Integer page,
        @Size(max = 240) String locator,
        @Size(max = 300) String valueText,
        @Digits(integer = 12, fraction = 8) BigDecimal valueNumber,
        @Size(max = 24) String unit,
        @DecimalMin("0") @Digits(integer = 12, fraction = 8) BigDecimal toleranceMinus,
        @DecimalMin("0") @Digits(integer = 12, fraction = 8) BigDecimal tolerancePlus) {}
