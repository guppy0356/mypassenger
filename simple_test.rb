#!/usr/bin/env ruby
# frozen_string_literal: true

require 'net/http'
require 'json'
require 'uri'

# Configuration
BASE_URL = 'http://localhost:3000'
BOOKS_ENDPOINT = '/books'

# Helper method to make HTTP requests
def make_request(method, path, body = nil)
  uri = URI("#{BASE_URL}#{path}")
  http = Net::HTTP.new(uri.host, uri.port)

  request = case method
            when :get
              Net::HTTP::Get.new(uri)
            when :post
              Net::HTTP::Post.new(uri)
            when :delete
              Net::HTTP::Delete.new(uri)
            end

  request['Content-Type'] = 'application/json'

  request.body = body.to_json if body

  response = http.request(request)
  [response.code.to_i, response.body]
end

# Test flow
puts "=" * 50
puts "Rails API Simple Test"
puts "=" * 50
puts

# Step 1: Create a book
puts "1. Creating a new book (POST #{BOOKS_ENDPOINT})..."
book_data = {
  book: {
    title: "The Ruby Programming Language",
    author: "Yukihiro Matsumoto",
    price: 3500
  }
}

status, body = make_request(:post, BOOKS_ENDPOINT, book_data)
puts "   Status: #{status}"
puts "   Response: #{body}"

if status == 201
  created_book = JSON.parse(body)
  book_id = created_book['id']
  puts "   ✓ Book created successfully (ID: #{book_id})"
else
  puts "   ✗ Failed to create book"
  exit 1
end

puts

# Step 2: Get all books
puts "2. Fetching all books (GET #{BOOKS_ENDPOINT})..."
status, body = make_request(:get, BOOKS_ENDPOINT)
puts "   Status: #{status}"
puts "   Response: #{body}"

if status == 200
  books = JSON.parse(body)
  puts "   ✓ Found #{books.length} book(s)"
else
  puts "   ✗ Failed to fetch books"
  exit 1
end

puts

# Step 3: Get the specific book
puts "3. Fetching the created book (GET #{BOOKS_ENDPOINT}/#{book_id})..."
status, body = make_request(:get, "#{BOOKS_ENDPOINT}/#{book_id}")
puts "   Status: #{status}"
puts "   Response: #{body}"

if status == 200
  puts "   ✓ Book retrieved successfully"
else
  puts "   ✗ Failed to retrieve book"
  exit 1
end

puts

# Step 4: Delete the book
puts "4. Deleting the book (DELETE #{BOOKS_ENDPOINT}/#{book_id})..."
status, body = make_request(:delete, "#{BOOKS_ENDPOINT}/#{book_id}")
puts "   Status: #{status}"
puts "   Response: #{body.empty? ? '(empty)' : body}"

if status == 204
  puts "   ✓ Book deleted successfully"
else
  puts "   ✗ Failed to delete book"
  exit 1
end

puts

# Step 5: Verify deletion
puts "5. Verifying deletion (GET #{BOOKS_ENDPOINT}/#{book_id})..."
status, body = make_request(:get, "#{BOOKS_ENDPOINT}/#{book_id}")
puts "   Status: #{status}"
puts "   Response: #{body}"

if status == 404
  puts "   ✓ Book not found (as expected)"
else
  puts "   ✗ Book still exists (unexpected)"
  exit 1
end

puts
puts "=" * 50
puts "All tests passed! ✓"
puts "=" * 50
