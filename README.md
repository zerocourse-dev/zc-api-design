# API Design Document

A ZeroCourse project for Course 10.1: System Design Methodology (Week 2).

## What You'll Build

Implement an `ApiDesigner` class that programmatically builds a complete REST API specification for a social media platform. The output is an OpenAPI 3.0-compatible structure exported as YAML.

| Method | Description |
|--------|-------------|
| `add_endpoint(...)` | Add an endpoint with method, path, responses, params |
| `build_schema(name, properties)` | Define a reusable data schema |
| `pagination_params(default, max)` | Generate page/per_page query params |
| `rate_limit_headers(rpm)` | Generate rate limit response headers |
| `user_endpoints` | Add all 5 user CRUD + list endpoints |
| `post_endpoints` | Add all 6 post endpoints (incl. list by user) |
| `comment_endpoints` | Add 3 comment endpoints |
| `like_endpoints` | Add 3 like endpoints |
| `follow_endpoints` | Add 4 follow endpoints |
| `feed_endpoints` | Add 1 feed endpoint |
| `to_openapi` | Build complete OpenAPI 3.0 spec hash |
| `to_yaml` | Export spec as YAML string |
| `endpoints_by_tag(tag)` | Filter endpoints by tag |
| `summary` | Return counts and overview |

## Resources to Design

| Resource | Endpoints | Operations |
|----------|-----------|------------|
| Users | 5 | Create, Get, Update, Delete, List |
| Posts | 6 | Create, Get, Update, Delete, List, List by User |
| Comments | 3 | Create, List for Post, Delete |
| Likes | 3 | Like, Unlike, List Likers |
| Follows | 4 | Follow, Unfollow, List Followers, List Following |
| Feed | 1 | Get User Feed |

**Total: 22 endpoints**

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/api_designer.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- Start with `add_endpoint` — it's the core building block everything else uses.
- Then implement `build_schema` and `pagination_params`.
- The resource methods (`user_endpoints`, `post_endpoints`, etc.) just call `add_endpoint` repeatedly.
- `to_openapi` assembles everything into the OpenAPI 3.0 structure.
- Use the PRESETS for HTTP methods and status codes for validation.

## Running Tests

```bash
bundle exec rspec                        # Run all tests
bundle exec rspec --format doc           # Verbose output
bundle exec rspec spec/ -e "user"        # Run only user-related tests
```
