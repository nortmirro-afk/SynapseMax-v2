export async function onRequestGet({ request, env }) {
  const apiKey = env.TMDB_API_KEY;

  if (!apiKey) {
    return Response.json(
      { error: "TMDB_API_KEY is not configured in Cloudflare." },
      { status: 503 }
    );
  }

  const url = new URL(request.url);
  const query = (url.searchParams.get("query") || "").trim();

  if (query.length > 100) {
    return Response.json({ error: "Search query is too long." }, { status: 400 });
  }

  const endpoint = query
    ? "https://api.themoviedb.org/3/search/movie"
    : "https://api.themoviedb.org/3/trending/movie/week";

  const apiUrl = new URL(endpoint);
  apiUrl.searchParams.set("api_key", apiKey);
  apiUrl.searchParams.set("language", "en-US");
  if (query) apiUrl.searchParams.set("query", query);

  try {
    const response = await fetch(apiUrl);
    if (!response.ok) {
      return Response.json({ error: "TMDB request failed. Check your API key." }, { status: 502 });
    }

    const data = await response.json();
    const results = (data.results || []).map(movie => ({
      id: movie.id,
      title: movie.title || movie.original_title || "Untitled",
      year: movie.release_date ? movie.release_date.slice(0, 4) : "",
      rating: movie.vote_average || 0,
      poster: movie.poster_path
        ? "https://image.tmdb.org/t/p/w500" + movie.poster_path
        : null
    }));

    return Response.json({ results }, {
      headers: {
        "Cache-Control": "public, max-age=300",
        "X-Content-Type-Options": "nosniff"
      }
    });
  } catch {
    return Response.json({ error: "Unable to reach TMDB. Try again later." }, { status: 502 });
  }
}
