mod db;
mod models;

#[tokio::main]
async fn main() {
    let pool = db::create_pool().await;
    
    let tables = vec!["assets", "vulnerabilities", "standards", "vuln_history", "remediation_tasks", "compliance_mappings", "scans"];
    
    for table in tables {
        let exists: (bool,) = sqlx::query_as("SELECT EXISTS (SELECT FROM information_schema.tables WHERE table_name = $1)")
            .bind(table)
            .fetch_one(&pool)
            .await
            .expect("Query failed");
            
        println!("Table '{}' exists: {}", table, exists.0);
    }
}
