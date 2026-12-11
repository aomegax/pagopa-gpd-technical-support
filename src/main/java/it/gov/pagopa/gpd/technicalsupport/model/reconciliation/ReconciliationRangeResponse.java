package it.gov.pagopa.gpd.technicalsupport.model.reconciliation;

import com.fasterxml.jackson.annotation.JsonInclude;
import it.gov.pagopa.gpd.technicalsupport.model.reconciliation.cosmos.ReconciliationRangeDocument;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Public progress snapshot; Cosmos metadata, dispatch details and lease ownership stay internal. */
@JsonInclude(JsonInclude.Include.ALWAYS)
public record ReconciliationRangeResponse(
    String executionId,
    String environment,
    String from,
    String to,
    List<String> serviceTypes,
    String status,
    String currentDay,
    int totalDays,
    int completedDays,
    int remainingDays,
    String createdAt,
    String updatedAt,
    String completedAt,
    Map<String, Object> lastError) {

  public static ReconciliationRangeResponse fromDocument(ReconciliationRangeDocument document) {
    return new ReconciliationRangeResponse(
        document.executionId(), document.environment(), document.from(), document.to(),
        List.copyOf(document.serviceTypes()), document.status(), document.currentDay(),
        document.totalDays(), document.completedDays(), document.remainingDays(),
        document.createdAt(), document.updatedAt(), document.completedAt(),
        document.lastError() == null ? Map.of() : Collections.unmodifiableMap(new LinkedHashMap<>(document.lastError())));
  }
}
