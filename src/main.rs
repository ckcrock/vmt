mod db;
mod models;

use axum::{
    routing::get,
    Json, Router,
    extract::State,
};
use sqlx::PgPool;
use models::Asset;
use std::net::SocketAddr;

#[tokio::main]
async fn main() {
    // Initialize tracing
    tracing_subscriber::fmt::init();

    tracing::info!("Starting Vulnerability Management Tool...");

    // Create database pool
    let pool = db::create_pool().await;
    tracing::info!("Database connection established.");

    // Run migrations
    match sqlx::migrate!("./migrations").run(&pool).await {
        Ok(_) => tracing::info!("Migrations ran successfully."),
        Err(e) => {
            tracing::error!("Failed to run migrations: {}", e);
            return;
        }
    }

    // Build our application with a route
    let app = Router::new()
        .route("/api/assets", get(list_assets))
        .with_state(pool);

    // Run it
    let addr = SocketAddr::from(([0, 0, 0, 0], 3000));
    tracing::info!("Listening on {}", addr);
    
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}

async fn list_assets(
    State(pool): State<PgPool>,
) -> Json<Vec<Asset>> {
    let assets = sqlx::query_as::<_, Asset>("SELECT * FROM assets")
        .fetch_all(&pool)
        .await
        .expect("Failed to fetch assets");

    Json(assets)
}
