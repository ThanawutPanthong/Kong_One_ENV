#!/bin/bash

# Kong API Testing Script
# This script demonstrates various Kong features and API calls

echo "========================================"
echo "Kong Gateway Learning - Testing Script"
echo "========================================"

BASE_URL="http://localhost:8000"
ADMIN_URL="http://localhost:8001"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_section() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

# Function to check if Kong is ready
check_kong_status() {
    print_section "Checking Kong Status"
    
    if curl -s -f $ADMIN_URL/status > /dev/null; then
        print_status "Kong Admin API is ready"
        return 0
    else
        print_error "Kong Admin API is not ready"
        return 1
    fi
}

# Function to list Kong services
list_services() {
    print_section "Kong Services"
    curl -s $ADMIN_URL/services | jq -r '.data[] | "Service: \(.name) -> \(.host):\(.port)"' 2>/dev/null || \
    curl -s $ADMIN_URL/services | grep -o '"name":"[^"]*"' | sed 's/"name"://g; s/"//g'
}

# Function to list Kong routes
list_routes() {
    print_section "Kong Routes"
    curl -s $ADMIN_URL/routes | jq -r '.data[] | "Route: \(.name) -> Paths: \(.paths[])"' 2>/dev/null || \
    curl -s $ADMIN_URL/routes | grep -o '"name":"[^"]*"'
}

# Function to list Kong plugins
list_plugins() {
    print_section "Kong Plugins"
    curl -s $ADMIN_URL/plugins | jq -r '.data[] | "Plugin: \(.name) on service: \(.service.name // "global")"' 2>/dev/null || \
    curl -s $ADMIN_URL/plugins | grep -o '"name":"[^"]*"'
}

# Function to test authentication
test_authentication() {
    print_section "Testing Authentication Flow"
    
    print_status "1. Getting JWT token..."
    TOKEN_RESPONSE=$(curl -s -X POST $BASE_URL/authen-service/auth/login \
        -H "Content-Type: application/json" \
        -d '{"username":"john","password":"changeme"}')
    
    # Extract token (works with or without jq)
    if command -v jq &> /dev/null; then
        TOKEN=$(echo $TOKEN_RESPONSE | jq -r '.access_token')
    else
        TOKEN=$(echo $TOKEN_RESPONSE | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)
    fi
    
    if [ "$TOKEN" != "null" ] && [ -n "$TOKEN" ]; then
        print_status "Token received successfully"
        echo "Token: ${TOKEN:0:50}..."
        
        print_status "2. Testing protected service with token..."
        PROTECTED_RESPONSE=$(curl -s -H "Authorization: Bearer $TOKEN" $BASE_URL/test-service)
        echo "Response: $PROTECTED_RESPONSE"
        
        print_status "3. Testing another protected service..."
        PROTECTED_RESPONSE2=$(curl -s -H "Authorization: Bearer $TOKEN" $BASE_URL/test2-service)
        echo "Response: $PROTECTED_RESPONSE2"
        
        return 0
    else
        print_error "Failed to get token"
        echo "Response: $TOKEN_RESPONSE"
        return 1
    fi
}

# Function to test unauthorized access
test_unauthorized() {
    print_section "Testing Unauthorized Access"
    
    print_status "Attempting to access protected service without token..."
    UNAUTH_RESPONSE=$(curl -s -w "\nHTTP Status: %{http_code}" $BASE_URL/test-service)
    echo "Response: $UNAUTH_RESPONSE"
}

# Function to show Kong metrics
show_metrics() {
    print_section "Kong Metrics & Status"
    
    print_status "Kong Status:"
    curl -s $ADMIN_URL/status | jq '.' 2>/dev/null || curl -s $ADMIN_URL/status
    
    print_status "\nConnections Info:"
    curl -s $ADMIN_URL | jq '.connections' 2>/dev/null || curl -s $ADMIN_URL | grep -A5 '"connections"'
}

# Function to demonstrate rate limiting (if enabled)
test_rate_limiting() {
    print_section "Testing Rate Limiting (if configured)"
    
    print_status "Making multiple requests to test rate limiting..."
    for i in {1..5}; do
        echo "Request $i:"
        curl -s -w "HTTP Status: %{http_code}\n" $BASE_URL/authen-service/auth/validate \
            -H "Authorization: Bearer invalid_token" > /dev/null
        sleep 1
    done
}

# Main execution
main() {
    print_section "Kong Gateway Testing Suite"
    
    # Check if Kong is ready
    if ! check_kong_status; then
        print_error "Kong is not ready. Please start Kong first with: ./setup-kong.sh"
        exit 1
    fi
    
    # List Kong configuration
    list_services
    list_routes  
    list_plugins
    
    # Test authentication flow
    if test_authentication; then
        print_status "Authentication tests passed!"
    else
        print_warning "Authentication tests failed"
    fi
    
    # Test unauthorized access
    test_unauthorized
    
    # Show metrics
    show_metrics
    
    print_section "Testing Complete"
    echo ""
    echo "Useful URLs:"
    echo "- Kong Proxy: http://localhost:8000"
    echo "- Kong Admin API: http://localhost:8001"
    echo "- Kong Manager: http://localhost:8002"
    echo ""
    echo "To monitor Kong in real-time:"
    echo "  docker compose logs -f kong"
    echo ""
    echo "To see all services status:"
    echo "  docker compose ps"
}

# Run main function
main "$@"