use sqlx::{PgPool, postgres::PgPoolOptions};
use std::env;

pub async fn create_pool() -> PgPool {
    dotenvy::dotenv().ok();
    let database_url = env::var("DATABASE_URL")
        .expect("DATABASE_URL must be set in .env");

    PgPoolOptions::new()
        .max_connections(20)
        .connect(&database_url)
        .await
        .expect("Failed to create PostgreSQL pool")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn test_db_connectivity() {
        dotenvy::dotenv().ok();
        let database_url = std::env::var("DATABASE_URL");
        
        if let Ok(url) = database_url {
            // Only attempt connection if URL is set
            let pool = PgPoolOptions::new()
                .max_connections(1)
                .acquire_timeout(std::time::Duration::from_secs(2))
                .connect(&url)
                .await;
            
            assert!(pool.is_ok(), "Database connection failed: {:?}", pool.err());
        } else {
            panic!("DATABASE_URL not set for test");
        }
    }
}
