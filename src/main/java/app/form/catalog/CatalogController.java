package app.form.catalog;

import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/catalog")
class CatalogController {

    private final CatalogService catalog;

    CatalogController(CatalogService catalog) {
        this.catalog = catalog;
    }

    @GetMapping("/{resource}")
    CatalogPage list(@PathVariable String resource, @RequestParam MultiValueMap<String, String> query) {
        return catalog.list(resource, new CatalogInput(query));
    }

    @GetMapping("/search")
    CatalogPage search(@RequestParam MultiValueMap<String, String> query) {
        return catalog.search(new CatalogInput(query));
    }

    @GetMapping("/comparison")
    CatalogService.Comparison comparison(@RequestParam MultiValueMap<String, String> query) {
        return catalog.compare(new CatalogInput(query));
    }

    @GetMapping("/compatibility")
    CatalogService.Compatibility compatibility(@RequestParam MultiValueMap<String, String> query) {
        return catalog.compatibility(new CatalogInput(query));
    }
}
