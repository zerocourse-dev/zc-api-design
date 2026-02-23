# frozen_string_literal: true

require "yaml"

# API Design Document
#
# Build a complete REST API specification for a social media platform.
# The specification follows OpenAPI 3.0 structure as Ruby hashes, then
# exports to YAML. You'll define endpoints for users, posts, comments,
# likes, follows, and feed.
#
# Hint: Start with add_endpoint, then build_schema, then the resource
# methods (user_endpoints, post_endpoints, etc.). The to_openapi method
# ties everything together.

class ApiDesigner
  VALID_METHODS = %w[GET POST PUT PATCH DELETE].freeze
  VALID_STATUS_CODES = (100..599).freeze
  VALID_AUTH_TYPES = %w[bearer api_key oauth2].freeze
  VALID_PARAM_LOCATIONS = %w[path query header].freeze

  attr_reader :endpoints, :schemas, :api_info

  # Initialize with API metadata.
  #
  # @param title [String] API title
  # @param version [String] API version (e.g., "1.0.0")
  # @param description [String] API description
  def initialize(title:, version:, description:)
    raise NotImplementedError, "Implement initialize"
  end

  # Add an endpoint to the API specification.
  #
  # @param method [String] HTTP method (GET, POST, PUT, PATCH, DELETE)
  # @param path [String] URL path (e.g., "/users", "/posts/{id}")
  # @param summary [String] short description of the endpoint
  # @param responses [Hash] status code => description mapping (e.g., { 200 => "Success", 404 => "Not found" })
  # @param params [Array<Hash>] parameter definitions, each with :name, :in, :type, :required
  # @param request_body [Hash, nil] request body schema (for POST/PUT/PATCH)
  # @param auth_required [Boolean] whether authentication is required
  # @param tags [Array<String>] tags for grouping endpoints
  # @return [Hash] the endpoint definition that was added
  # @raise [ArgumentError] if method is invalid
  #
  # Example:
  #   add_endpoint(
  #     method: "GET", path: "/users/{id}", summary: "Get user by ID",
  #     responses: { 200 => "User found", 404 => "User not found" },
  #     params: [{ name: "id", in: "path", type: "integer", required: true }],
  #     tags: ["Users"]
  #   )
  def add_endpoint(method:, path:, summary:, responses:, params: [], request_body: nil, auth_required: true, tags: [])
    raise NotImplementedError, "Implement add_endpoint"
  end

  # Build a reusable schema definition (like an OpenAPI component schema).
  # Returns a hash representing the schema.
  #
  # @param name [String] schema name (e.g., "User", "Post")
  # @param properties [Hash] property name => { type:, description:, required: } mapping
  # @return [Hash] the schema definition
  # @raise [ArgumentError] if name is empty or properties is empty
  #
  # Example:
  #   build_schema("User", {
  #     "id" => { type: "integer", description: "Unique identifier", required: true },
  #     "username" => { type: "string", description: "Username", required: true },
  #     "email" => { type: "string", description: "Email address", required: true },
  #     "bio" => { type: "string", description: "User biography", required: false }
  #   })
  def build_schema(name, properties)
    raise NotImplementedError, "Implement build_schema"
  end

  # Define pagination parameters for list endpoints.
  # Returns an array of parameter hashes for page and per_page.
  #
  # @param default_per_page [Integer] default items per page (default: 20)
  # @param max_per_page [Integer] maximum items per page (default: 100)
  # @return [Array<Hash>] array of two parameter definitions
  #
  # Example:
  #   pagination_params(25, 50)
  #   # => [{ name: "page", in: "query", ... }, { name: "per_page", in: "query", ... }]
  def pagination_params(default_per_page = 20, max_per_page = 100)
    raise NotImplementedError, "Implement pagination_params"
  end

  # Define rate limit headers that should appear in responses.
  # Returns a hash of header name => description pairs.
  #
  # @param requests_per_minute [Integer] rate limit (default: 60)
  # @return [Hash] header definitions
  #
  # Example:
  #   rate_limit_headers(100)
  #   # => { "X-RateLimit-Limit" => ..., "X-RateLimit-Remaining" => ..., "X-RateLimit-Reset" => ... }
  def rate_limit_headers(requests_per_minute = 60)
    raise NotImplementedError, "Implement rate_limit_headers"
  end

  # Add all user management endpoints: create, get, update, delete, list.
  # Uses the User schema. Stores endpoints and returns the count added.
  #
  # @return [Integer] number of endpoints added
  def user_endpoints
    raise NotImplementedError, "Implement user_endpoints"
  end

  # Add all post endpoints: create, get, update, delete, list, list by user.
  # Uses the Post schema. Stores endpoints and returns the count added.
  #
  # @return [Integer] number of endpoints added
  def post_endpoints
    raise NotImplementedError, "Implement post_endpoints"
  end

  # Add all comment endpoints: create, list for post, delete.
  # Uses the Comment schema. Returns the count added.
  #
  # @return [Integer] number of endpoints added
  def comment_endpoints
    raise NotImplementedError, "Implement comment_endpoints"
  end

  # Add all like endpoints: like a post, unlike a post, list likers.
  # Returns the count added.
  #
  # @return [Integer] number of endpoints added
  def like_endpoints
    raise NotImplementedError, "Implement like_endpoints"
  end

  # Add all follow endpoints: follow user, unfollow, list followers, list following.
  # Returns the count added.
  #
  # @return [Integer] number of endpoints added
  def follow_endpoints
    raise NotImplementedError, "Implement follow_endpoints"
  end

  # Add feed endpoint: get authenticated user's feed (paginated).
  # Returns the count added.
  #
  # @return [Integer] number of endpoints added
  def feed_endpoints
    raise NotImplementedError, "Implement feed_endpoints"
  end

  # Build the complete OpenAPI 3.0 specification as a Ruby hash.
  # Includes info, paths, components (schemas + security schemes), and tags.
  #
  # @return [Hash] complete OpenAPI spec
  def to_openapi
    raise NotImplementedError, "Implement to_openapi"
  end

  # Export the OpenAPI spec as a YAML string.
  #
  # @return [String] YAML representation of the spec
  def to_yaml
    raise NotImplementedError, "Implement to_yaml"
  end

  # Return all endpoints for a given tag.
  #
  # @param tag [String] the tag to filter by
  # @return [Array<Hash>] matching endpoints
  def endpoints_by_tag(tag)
    raise NotImplementedError, "Implement endpoints_by_tag"
  end

  # Return a summary: total endpoints, schemas, tags used.
  #
  # @return [Hash] { total_endpoints:, total_schemas:, tags:, methods: }
  def summary
    raise NotImplementedError, "Implement summary"
  end
end
