package app.form.catalog;

import java.util.List;
import java.util.Map;

record CatalogPage(List<Map<String, Object>> items, int page, int size, long totalElements) {}
