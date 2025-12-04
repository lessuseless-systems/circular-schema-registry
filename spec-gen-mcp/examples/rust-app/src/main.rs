//! Example Rust application demonstrating Pydantic Logfire integration
//!
//! This application shows how to use Logfire for:
//! - Basic logging
//! - Structured spans
//! - Metrics collection
//! - Error tracking

use logfire;
use std::error::Error;
use std::time::Duration;
use tokio::time::sleep;

#[tokio::main]
async fn main() -> Result<(), Box<dyn Error>> {
    // Initialize Logfire with default configuration
    // This reads from environment variables like LOGFIRE_TOKEN
    let logfire = logfire::configure().finish()?;

    // Create a shutdown guard to ensure proper cleanup
    let _guard = logfire.shutdown_guard();

    logfire::info!("Application started successfully");

    // Example 1: Simple logging with different levels
    example_simple_logging();

    // Example 2: Structured logging with attributes
    example_structured_logging();

    // Example 3: Spans for tracking operations
    example_spans().await;

    // Example 4: Nested spans
    example_nested_spans().await;

    // Example 5: Error tracking
    example_error_tracking().await;

    // Example 6: Metrics
    example_metrics();

    logfire::info!("Application completed successfully");

    Ok(())
}

/// Example 1: Simple logging at different levels
fn example_simple_logging() {
    logfire::trace!("This is a trace message - very detailed");
    logfire::debug!("This is a debug message - for debugging");
    logfire::info!("This is an info message - general information");
    logfire::warn!("This is a warning message - something to watch");
    logfire::error!("This is an error message - something went wrong");
}

/// Example 2: Structured logging with key-value pairs
fn example_structured_logging() {
    let user_id = 12345;
    let username = "alice";
    let action = "login";

    logfire::info!(
        user_id = user_id,
        username = username,
        action = action,
        "User action recorded"
    );

    // With computed values
    let request_duration_ms = 42;
    logfire::info!(
        duration_ms = request_duration_ms,
        duration_sec = request_duration_ms as f64 / 1000.0,
        "Request completed"
    );
}

/// Example 3: Using spans to track operations
async fn example_spans() {
    // Create a span to track an operation
    let _span = logfire::span!("process_data", {
        operation = "data_processing",
        batch_size = 100
    });

    logfire::info!("Processing data batch...");
    sleep(Duration::from_millis(100)).await;
    logfire::info!("Data batch processed successfully");

    // Span automatically ends when it goes out of scope
}

/// Example 4: Nested spans for hierarchical operations
async fn example_nested_spans() {
    let _parent = logfire::span!("handle_request", {
        request_id = "req-123",
        endpoint = "/api/users"
    });

    logfire::info!("Handling user request");

    // Nested span for database query
    {
        let _db_span = logfire::span!("database_query", {
            query_type = "SELECT",
            table = "users"
        });

        logfire::debug!("Executing database query");
        sleep(Duration::from_millis(50)).await;
        logfire::debug!(rows_returned = 5, "Query completed");
    }

    // Nested span for response preparation
    {
        let _response_span = logfire::span!("prepare_response", {
            format = "json"
        });

        logfire::debug!("Preparing response");
        sleep(Duration::from_millis(25)).await;
        logfire::debug!(response_size_bytes = 1024, "Response ready");
    }

    logfire::info!("Request handled successfully");
}

/// Example 5: Error tracking and handling
async fn example_error_tracking() {
    let _span = logfire::span!("risky_operation", {
        operation_type = "file_processing"
    });

    match perform_risky_operation().await {
        Ok(result) => {
            logfire::info!(
                result = result,
                "Operation completed successfully"
            );
        }
        Err(e) => {
            logfire::error!(
                error = %e,
                error_type = "ProcessingError",
                "Operation failed"
            );
        }
    }
}

/// Simulated risky operation that might fail
async fn perform_risky_operation() -> Result<String, &'static str> {
    sleep(Duration::from_millis(50)).await;

    // Simulate success
    Ok("Operation result".to_string())
}

/// Example 6: Metrics collection
fn example_metrics() {
    // Counter metric - tracks cumulative values
    let request_counter = logfire::u64_counter("http_requests_total")
        .with_description("Total number of HTTP requests")
        .init();

    request_counter.add(1, &[]);
    request_counter.add(1, &[]);
    request_counter.add(1, &[]);

    logfire::info!(count = 3, "Recorded request counter");

    // Histogram metric - tracks distribution of values
    let response_time = logfire::f64_histogram("http_response_time_seconds")
        .with_description("HTTP response time in seconds")
        .init();

    response_time.record(0.123, &[]);
    response_time.record(0.234, &[]);
    response_time.record(0.456, &[]);

    logfire::info!("Recorded response time histogram");

    // Gauge metric - tracks current values
    let active_connections = logfire::u64_gauge("active_connections")
        .with_description("Number of active connections")
        .init();

    active_connections.record(42, &[]);

    logfire::info!(connections = 42, "Recorded active connections gauge");
}
