{
  "openapi": "3.1.0",
  "info": {
    "description": "Technical support APIs for GPD",
    "title": "GPD Technical Support",
    "version": "0.0.1-2-PIDM-1995-debt-positions-status-reconciliation"
  },
  "servers": [
    {
      "url": "https://${host}/gpd-technical-support"
    }
  ],
  "paths": {
    "/internal/position-status-reconciliation": {
      "parameters": [
        {
          "description": "This header identifies the call, if not passed it is self-generated. This ID is returned in the response.",
          "in": "header",
          "name": "X-Request-Id",
          "schema": {
            "type": "string"
          }
        }
      ],
      "post": {
        "description": "Starts an asynchronous reconciliation process for the requested date interval and service types.",
        "operationId": "start",
        "requestBody": {
          "content": {
            "application/json": {
              "schema": {
                "$ref": "#/components/schemas/PositionStatusReconciliationRequest"
              }
            }
          },
          "required": true
        },
        "responses": {
          "202": {
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/PositionStatusReconciliationResponse"
                }
              }
            },
            "description": "Reconciliation request accepted",
            "headers": {
              "X-Request-Id": {
                "description": "This header identifies the call",
                "schema": {
                  "type": "string"
                }
              }
            }
          },
          "400": {
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/PositionStatusReconciliationResponse"
                }
              }
            },
            "description": "Invalid reconciliation request",
            "headers": {
              "X-Request-Id": {
                "description": "This header identifies the call",
                "schema": {
                  "type": "string"
                }
              }
            }
          },
          "401": {
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/PositionStatusReconciliationResponse"
                }
              }
            },
            "description": "Unauthorized",
            "headers": {
              "X-Request-Id": {
                "description": "This header identifies the call",
                "schema": {
                  "type": "string"
                }
              }
            }
          },
          "500": {
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/PositionStatusReconciliationResponse"
                }
              }
            },
            "description": "Internal server error",
            "headers": {
              "X-Request-Id": {
                "description": "This header identifies the call",
                "schema": {
                  "type": "string"
                }
              }
            }
          }
        },
        "summary": "Start payment position status reconciliation",
        "tags": [
          "position-status-reconciliation-controller"
        ]
      }
    },
    "/internal/position-status-reconciliation/ranges": {
      "post": {
        "summary": "Create or retrieve a reconciliation range",
        "description": "Persists the range for discovery by the persistent worker. Dates are inclusive. Idempotency-Key must contain 1 to 128 visible ASCII characters without spaces. The same key and normalized parameters return the current range without resetting it, including terminal ranges. Different parameters with the same key return 409. A 202 response acknowledges persistence, not completion or immediate execution. Daily submissions always use force=false; this API does not expose forced reprocessing.",
        "operationId": "createReconciliationRange",
        "parameters": [
          {
            "name": "Idempotency-Key",
            "in": "header",
            "required": true,
            "description": "Stable key for one logical range request. Reuse it for retries.",
            "schema": {
              "type": "string",
              "minLength": 1,
              "maxLength": 128,
              "pattern": "^[!-~]+$"
            }
          }
        ],
        "requestBody": {
          "required": true,
          "content": {
            "application/json": {
              "schema": {
                "$ref": "#/components/schemas/ReconciliationRangeRequest"
              }
            }
          }
        },
        "responses": {
          "202": {
            "description": "Range persisted or existing range returned",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ReconciliationRangeResponse"
                }
              }
            },
            "headers": {
              "Location": {
                "description": "Relative URI for polling; resolve it against the POST request URI.",
                "schema": {
                  "type": "string",
                  "format": "uri-reference"
                }
              }
            }
          },
          "400": {
            "description": "Invalid input",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "401": {
            "description": "Unauthorized",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "409": {
            "description": "Idempotency-Key reused with different parameters",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "500": {
            "description": "Internal server error",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          }
        }
      }
    },
    "/internal/position-status-reconciliation/ranges/{executionId}": {
      "get": {
        "summary": "Read reconciliation range progress",
        "operationId": "getReconciliationRange",
        "parameters": [
          {
            "name": "executionId",
            "in": "path",
            "required": true,
            "schema": {
              "type": "string",
              "format": "uuid"
            }
          }
        ],
        "responses": {
          "200": {
            "description": "Current range progress",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ReconciliationRangeResponse"
                }
              }
            }
          },
          "400": {
            "description": "Invalid input",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "401": {
            "description": "Unauthorized",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "404": {
            "description": "Range not found in this environment",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          },
          "500": {
            "description": "Internal server error",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/ProblemJson"
                }
              }
            }
          }
        }
      }
    }
  },
  "components": {
    "schemas": {
      "PositionStatusReconciliationRequest": {
        "type": "object",
        "properties": {
          "force": {
            "type": "boolean"
          },
          "from": {
            "type": "string",
            "format": "date"
          },
          "serviceTypes": {
            "type": "array",
            "items": {
              "type": "string",
              "enum": [
                "ACA",
                "GPD",
                "WISP"
              ]
            },
            "minItems": 1
          },
          "to": {
            "type": "string",
            "format": "date"
          }
        },
        "required": [
          "from",
          "serviceTypes",
          "to"
        ]
      },
      "PositionStatusReconciliationResponse": {
        "type": "object",
        "properties": {
          "accepted": {
            "type": "boolean"
          },
          "runs": {
            "type": "array",
            "items": {
              "$ref": "#/components/schemas/ReconciliationRunResponse"
            }
          }
        }
      },
      "ReconciliationRunResponse": {
        "type": "object",
        "properties": {
          "day": {
            "type": "string",
            "format": "date"
          },
          "executionId": {
            "type": "string"
          },
          "logicalRunKey": {
            "type": "string"
          },
          "serviceTypes": {
            "type": "array",
            "items": {
              "type": "string",
              "enum": [
                "ACA",
                "GPD",
                "WISP"
              ]
            }
          },
          "status": {
            "type": "string",
            "enum": [
              "CREATED",
              "RUNNING",
              "DONE",
              "FAILED",
              "SKIPPED"
            ]
          }
        }
      },
      "ReconciliationRangeRequest": {
        "type": "object",
        "required": [
          "from",
          "to",
          "serviceTypes"
        ],
        "properties": {
          "from": {
            "type": "string",
            "format": "date"
          },
          "to": {
            "type": "string",
            "format": "date"
          },
          "serviceTypes": {
            "type": "array",
            "minItems": 1,
            "items": {
              "type": "string",
              "enum": [
                "ACA",
                "GPD",
                "WISP"
              ]
            }
          }
        },
        "description": "Inclusive date interval. The minimum processing delay applies; the daily API maximum window does not apply because the worker submits one day at a time."
      },
      "ReconciliationRangeResponse": {
        "type": "object",
        "properties": {
          "executionId": {
            "type": "string",
            "format": "uuid"
          },
          "environment": {
            "type": "string",
            "enum": [
              "dev",
              "uat",
              "prod"
            ]
          },
          "from": {
            "type": "string",
            "format": "date"
          },
          "to": {
            "type": "string",
            "format": "date"
          },
          "serviceTypes": {
            "type": "array",
            "items": {
              "type": "string",
              "enum": [
                "ACA",
                "GPD",
                "WISP"
              ]
            }
          },
          "status": {
            "type": "string",
            "enum": [
              "CREATED",
              "RUNNING",
              "COMPLETED",
              "FAILED",
              "BLOCKED",
              "PAUSED"
            ]
          },
          "currentDay": {
            "type": [
              "string",
              "null"
            ],
            "format": "date"
          },
          "totalDays": {
            "type": "integer",
            "format": "int32",
            "minimum": 0
          },
          "completedDays": {
            "type": "integer",
            "format": "int32",
            "minimum": 0
          },
          "remainingDays": {
            "type": "integer",
            "format": "int32",
            "minimum": 0
          },
          "createdAt": {
            "type": "string",
            "format": "date-time"
          },
          "updatedAt": {
            "type": "string",
            "format": "date-time"
          },
          "completedAt": {
            "type": [
              "string",
              "null"
            ],
            "format": "date-time"
          },
          "lastError": {
            "type": "object",
            "additionalProperties": true,
            "description": "Last persisted error, or an empty object when absent."
          }
        }
      },
      "ProblemJson": {
        "type": "object",
        "properties": {
          "title": {
            "type": "string"
          },
          "status": {
            "type": "integer"
          },
          "detail": {
            "type": "string"
          }
        }
      }
    },
    "securitySchemes": {
      "ApiKey": {
        "description": "API key required to access the service.",
        "in": "header",
        "name": "Ocp-Apim-Subscription-Key",
        "type": "apiKey"
      }
    }
  }
}
