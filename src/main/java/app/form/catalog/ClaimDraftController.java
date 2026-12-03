package app.form.catalog;

import jakarta.validation.Valid;
import java.security.Principal;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/admin")
class ClaimDraftController {

    private final ClaimDraftService claims;

    ClaimDraftController(ClaimDraftService claims) {
        this.claims = claims;
    }

    @PostMapping(path = "/characteristics", consumes = MediaType.APPLICATION_JSON_VALUE)
    ResponseEntity<ClaimDraftService.Created> create(@Valid @RequestBody ClaimDraft draft, Principal actor) {
        return ResponseEntity.status(HttpStatus.CREATED).cacheControl(CacheControl.noStore())
                .body(claims.create(draft, actor.getName()));
    }
}
