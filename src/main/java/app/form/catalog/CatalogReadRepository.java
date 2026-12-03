package app.form.catalog;

import jakarta.persistence.EntityManager;
import jakarta.persistence.Query;
import jakarta.persistence.Tuple;
import java.sql.Date;
import java.sql.Timestamp;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Repository;

@Repository
class CatalogReadRepository {

    private final EntityManager entityManager;

    CatalogReadRepository(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    long count(String sql, Map<String, ?> parameters) {
        return ((Number) bind(entityManager.createNativeQuery(sql), parameters).getSingleResult()).longValue();
    }

    List<Map<String, Object>> rows(String sql, Map<String, ?> parameters, int offset, int limit) {
        Query query = bind(entityManager.createNativeQuery(sql, Tuple.class), parameters);
        query.setFirstResult(offset);
        query.setMaxResults(limit);
        List<?> rows = query.getResultList();
        return rows.stream().map(row -> row((Tuple) row)).toList();
    }

    private static Query bind(Query query, Map<String, ?> parameters) {
        parameters.forEach(query::setParameter);
        return query;
    }

    private static Map<String, Object> row(Tuple tuple) {
        Map<String, Object> item = new LinkedHashMap<>();
        tuple.getElements().forEach(column ->
                item.put(column.getAlias(), jsonValue(tuple.get(column))));
        return item;
    }

    private static Object jsonValue(Object value) {
        return switch (value) {
            case Timestamp timestamp -> timestamp.toInstant();
            case Date date -> date.toLocalDate().toString();
            case null -> null;
            default -> value;
        };
    }
}
