use axum::{Router, routing::get};

#[tokio::main]
async fn main() {
    let app = Router::new().route(
        "/api/hello",
        get(|| async { "ratatoskr chatters hello :3" }),
    );

    // nginx proxies /api/ to this address
    let addr = std::env::var("RATATOSKR_LISTEN").unwrap_or_else(|_| "127.0.0.1:3000".into());
    let listener = tokio::net::TcpListener::bind(&addr)
        .await
        .unwrap_or_else(|e| panic!("cannot listen on {addr}: {e}"));
    axum::serve(listener, app).await.unwrap();
}
