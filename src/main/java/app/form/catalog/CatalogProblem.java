package app.form.catalog;

import org.springframework.http.HttpStatus;

final class CatalogProblem extends RuntimeException {
    final HttpStatus status;

    private CatalogProblem(HttpStatus status, String message) {
        super(message);
        this.status = status;
    }

    static CatalogProblem invalid(String message) {
        return new CatalogProblem(HttpStatus.BAD_REQUEST, message);
    }

    static CatalogProblem missing() {
        return new CatalogProblem(HttpStatus.NOT_FOUND, "Catalog record was not found.");
    }
}
