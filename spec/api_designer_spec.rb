# frozen_string_literal: true

RSpec.describe ApiDesigner do
  subject(:designer) do
    described_class.new(
      title: "Social Media API",
      version: "1.0.0",
      description: "A complete social media platform API"
    )
  end

  describe "#initialize" do
    it "stores API metadata" do
      expect(designer.api_info).to include(
        title: "Social Media API",
        version: "1.0.0",
        description: "A complete social media platform API"
      )
    end

    it "starts with empty endpoints and schemas" do
      expect(designer.endpoints).to be_empty
      expect(designer.schemas).to be_empty
    end
  end

  describe "#add_endpoint" do
    it "adds an endpoint and returns the definition" do
      result = designer.add_endpoint(
        method: "GET", path: "/users", summary: "List users",
        responses: { 200 => "Success" }, tags: ["Users"]
      )
      expect(result[:method]).to eq("GET")
      expect(result[:path]).to eq("/users")
      expect(designer.endpoints.length).to eq(1)
    end

    it "includes all provided fields" do
      result = designer.add_endpoint(
        method: "POST", path: "/users", summary: "Create user",
        responses: { 201 => "Created", 422 => "Validation error" },
        params: [{ name: "id", in: "path", type: "integer", required: true }],
        request_body: { "username" => "string", "email" => "string" },
        auth_required: true,
        tags: ["Users"]
      )
      expect(result[:responses]).to include(201, 422)
      expect(result[:request_body]).to include("username")
      expect(result[:auth_required]).to be true
    end

    it "raises ArgumentError for invalid HTTP method" do
      expect {
        designer.add_endpoint(method: "FETCH", path: "/x", summary: "X", responses: { 200 => "OK" })
      }.to raise_error(ArgumentError, /invalid.*method/i)
    end

    it "defaults auth_required to true" do
      result = designer.add_endpoint(
        method: "GET", path: "/health", summary: "Health check",
        responses: { 200 => "OK" }
      )
      expect(result[:auth_required]).to be true
    end

    it "allows setting auth_required to false" do
      result = designer.add_endpoint(
        method: "POST", path: "/auth/login", summary: "Login",
        responses: { 200 => "OK" }, auth_required: false
      )
      expect(result[:auth_required]).to be false
    end
  end

  describe "#build_schema" do
    it "creates a schema with required and optional properties" do
      schema = designer.build_schema("User", {
        "id" => { type: "integer", description: "Unique ID", required: true },
        "username" => { type: "string", description: "Username", required: true },
        "bio" => { type: "string", description: "Biography", required: false }
      })
      expect(schema[:name]).to eq("User")
      expect(schema[:properties]).to include("id", "username", "bio")
      expect(schema[:required]).to contain_exactly("id", "username")
    end

    it "stores the schema in the schemas collection" do
      designer.build_schema("Post", {
        "id" => { type: "integer", description: "ID", required: true }
      })
      expect(designer.schemas.length).to eq(1)
      expect(designer.schemas.first[:name]).to eq("Post")
    end

    it "raises ArgumentError for empty name" do
      expect {
        designer.build_schema("", { "id" => { type: "integer", description: "ID", required: true } })
      }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError for empty properties" do
      expect {
        designer.build_schema("Empty", {})
      }.to raise_error(ArgumentError)
    end
  end

  describe "#pagination_params" do
    it "returns page and per_page parameters" do
      params = designer.pagination_params
      names = params.map { |p| p[:name] }
      expect(names).to contain_exactly("page", "per_page")
    end

    it "uses provided defaults" do
      params = designer.pagination_params(25, 50)
      per_page_param = params.find { |p| p[:name] == "per_page" }
      expect(per_page_param[:default]).to eq(25)
      expect(per_page_param[:max]).to eq(50)
    end

    it "parameters are query params and not required" do
      params = designer.pagination_params
      params.each do |param|
        expect(param[:in]).to eq("query")
        expect(param[:required]).to be false
      end
    end
  end

  describe "#rate_limit_headers" do
    it "returns three standard rate limit headers" do
      headers = designer.rate_limit_headers
      expect(headers).to include(
        "X-RateLimit-Limit",
        "X-RateLimit-Remaining",
        "X-RateLimit-Reset"
      )
    end

    it "includes the limit value in the Limit header description" do
      headers = designer.rate_limit_headers(100)
      expect(headers["X-RateLimit-Limit"][:description]).to include("100")
    end
  end

  describe "#user_endpoints" do
    it "adds 5 user endpoints" do
      count = designer.user_endpoints
      expect(count).to eq(5)
      expect(designer.endpoints.length).to eq(5)
    end

    it "includes CRUD operations and list" do
      designer.user_endpoints
      methods_and_paths = designer.endpoints.map { |e| [e[:method], e[:path]] }
      expect(methods_and_paths).to include(["POST", "/users"])
      expect(methods_and_paths).to include(["GET", "/users/{id}"])
      expect(methods_and_paths).to include(["PUT", "/users/{id}"])
      expect(methods_and_paths).to include(["DELETE", "/users/{id}"])
      expect(methods_and_paths).to include(["GET", "/users"])
    end

    it "tags all endpoints with Users" do
      designer.user_endpoints
      designer.endpoints.each do |endpoint|
        expect(endpoint[:tags]).to include("Users")
      end
    end
  end

  describe "#post_endpoints" do
    it "adds 6 post endpoints" do
      count = designer.post_endpoints
      expect(count).to eq(6)
    end

    it "includes list by user endpoint" do
      designer.post_endpoints
      methods_and_paths = designer.endpoints.map { |e| [e[:method], e[:path]] }
      expect(methods_and_paths).to include(["GET", "/users/{user_id}/posts"])
    end

    it "tags all endpoints with Posts" do
      designer.post_endpoints
      designer.endpoints.each do |endpoint|
        expect(endpoint[:tags]).to include("Posts")
      end
    end
  end

  describe "#comment_endpoints" do
    it "adds 3 comment endpoints" do
      count = designer.comment_endpoints
      expect(count).to eq(3)
    end

    it "includes create, list, and delete" do
      designer.comment_endpoints
      methods = designer.endpoints.map { |e| e[:method] }
      expect(methods).to include("POST", "GET", "DELETE")
    end
  end

  describe "#like_endpoints" do
    it "adds 3 like endpoints" do
      count = designer.like_endpoints
      expect(count).to eq(3)
    end

    it "includes like, unlike, and list likers" do
      designer.like_endpoints
      methods_and_paths = designer.endpoints.map { |e| [e[:method], e[:path]] }
      expect(methods_and_paths).to include(["POST", "/posts/{id}/likes"])
      expect(methods_and_paths).to include(["DELETE", "/posts/{id}/likes"])
      expect(methods_and_paths).to include(["GET", "/posts/{id}/likes"])
    end
  end

  describe "#follow_endpoints" do
    it "adds 4 follow endpoints" do
      count = designer.follow_endpoints
      expect(count).to eq(4)
    end

    it "includes follow, unfollow, list followers, list following" do
      designer.follow_endpoints
      methods_and_paths = designer.endpoints.map { |e| [e[:method], e[:path]] }
      expect(methods_and_paths).to include(["POST", "/users/{id}/follow"])
      expect(methods_and_paths).to include(["DELETE", "/users/{id}/follow"])
      expect(methods_and_paths).to include(["GET", "/users/{id}/followers"])
      expect(methods_and_paths).to include(["GET", "/users/{id}/following"])
    end
  end

  describe "#feed_endpoints" do
    it "adds 1 feed endpoint" do
      count = designer.feed_endpoints
      expect(count).to eq(1)
    end

    it "is a GET /feed endpoint" do
      designer.feed_endpoints
      expect(designer.endpoints.first[:method]).to eq("GET")
      expect(designer.endpoints.first[:path]).to eq("/feed")
    end
  end

  describe "#to_openapi" do
    before do
      designer.user_endpoints
      designer.post_endpoints
    end

    it "returns a hash with openapi version" do
      spec = designer.to_openapi
      expect(spec["openapi"]).to eq("3.0.0")
    end

    it "includes info section with title and version" do
      spec = designer.to_openapi
      expect(spec["info"]["title"]).to eq("Social Media API")
      expect(spec["info"]["version"]).to eq("1.0.0")
    end

    it "includes paths grouped by path string" do
      spec = designer.to_openapi
      expect(spec["paths"]).to include("/users", "/users/{id}")
    end

    it "includes component schemas" do
      spec = designer.to_openapi
      expect(spec["components"]["schemas"]).to be_a(Hash)
    end

    it "includes security schemes" do
      spec = designer.to_openapi
      expect(spec["components"]["securitySchemes"]).to include("bearerAuth")
    end
  end

  describe "#to_yaml" do
    it "returns a valid YAML string" do
      designer.user_endpoints
      yaml_output = designer.to_yaml
      parsed = YAML.safe_load(yaml_output, permitted_classes: [Symbol])
      expect(parsed).to be_a(Hash)
      expect(parsed["openapi"]).to eq("3.0.0")
    end
  end

  describe "#endpoints_by_tag" do
    before do
      designer.user_endpoints
      designer.post_endpoints
    end

    it "filters endpoints by tag" do
      user_endpoints = designer.endpoints_by_tag("Users")
      expect(user_endpoints.length).to eq(5)
      user_endpoints.each do |ep|
        expect(ep[:tags]).to include("Users")
      end
    end

    it "returns empty array for unknown tag" do
      expect(designer.endpoints_by_tag("Unknown")).to be_empty
    end
  end

  describe "#summary" do
    before do
      designer.user_endpoints
      designer.post_endpoints
      designer.comment_endpoints
      designer.like_endpoints
      designer.follow_endpoints
      designer.feed_endpoints
    end

    it "counts total endpoints" do
      result = designer.summary
      expect(result[:total_endpoints]).to eq(22)
    end

    it "lists all unique tags" do
      result = designer.summary
      expect(result[:tags]).to include("Users", "Posts", "Comments", "Likes", "Follows", "Feed")
    end

    it "lists all HTTP methods used" do
      result = designer.summary
      expect(result[:methods]).to include("GET", "POST", "PUT", "DELETE")
    end

    it "counts total schemas" do
      result = designer.summary
      expect(result[:total_schemas]).to be >= 1
    end
  end

  describe "full API design" do
    it "produces a complete spec with all 22 endpoints" do
      designer.user_endpoints
      designer.post_endpoints
      designer.comment_endpoints
      designer.like_endpoints
      designer.follow_endpoints
      designer.feed_endpoints
      expect(designer.endpoints.length).to eq(22)
    end

    it "produces valid YAML with all resources" do
      designer.user_endpoints
      designer.post_endpoints
      designer.comment_endpoints
      designer.like_endpoints
      designer.follow_endpoints
      designer.feed_endpoints
      yaml_output = designer.to_yaml
      parsed = YAML.safe_load(yaml_output, permitted_classes: [Symbol])
      expect(parsed["paths"].keys.length).to be >= 10
    end
  end
end
