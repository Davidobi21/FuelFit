# Nigerian Foods API - Supabase Edge Functions

This directory contains Supabase Edge Functions that serve as API endpoints for the Nigerian Foods API.

## 📁 Structure

```
supabase/
├── functions/
│   ├── get-nigerian-foods/
│   │   └── index.ts          # Get all foods with pagination & filters
│   ├── get-food-by-id/
│   │   └── index.ts          # Get specific food by ID
│   └── _shared/
│       └── cors.ts           # Shared CORS headers
└── config.toml               # Supabase configuration
```

## 🚀 API Endpoints

### 1. Get All Nigerian Foods
**Endpoint:** `GET /get-nigerian-foods`

**Headers:**
- `x-api-key`: Your API key (required)

**Query Parameters:**
- `page` (optional): Page number for pagination (default: 1)
- `limit` (optional): Number of items per page (default: 20)
- `category` (optional): Filter by food category
- `search` (optional): Search in food name and description

**Example Request:**
```bash
curl -X GET "https://your-project.supabase.co/functions/v1/get-nigerian-foods?page=1&limit=10&category=Soups" \
  -H "x-api-key: your-api-key-here"
```

**Example Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "name": "Jollof Rice",
      "description": "Popular West African rice dish",
      "category": "Rice Dishes",
      "calories": 350,
      "protein": 12,
      "carbs": 55,
      "fats": 8,
      "fiber": 3
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 150,
    "totalPages": 15
  }
}
```

### 2. Get Food by ID
**Endpoint:** `GET /get-food-by-id/{id}`

**Headers:**
- `x-api-key`: Your API key (required)

**Example Request:**
```bash
curl -X GET "https://your-project.supabase.co/functions/v1/get-food-by-id/123e4567-e89b-12d3-a456-426614174000" \
  -H "x-api-key: your-api-key-here"
```

**Example Response:**
```json
{
  "success": true,
  "data": {
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "name": "Egusi Soup",
    "description": "Traditional Nigerian soup made with melon seeds",
    "category": "Soups",
    "calories": 450,
    "protein": 25,
    "carbs": 15,
    "fats": 35,
    "fiber": 5
  }
}
```

## 🔑 API Key Authentication

All endpoints require an API key passed in the `x-api-key` header. The API key:
- Must be active (`is_active = true`)
- Must not exceed usage limits (`requests_made < requests_limit`)
- Usage is tracked and updated with each request

## 🛠️ Development

### Prerequisites
- [Supabase CLI](https://supabase.com/docs/guides/cli) installed
- Deno runtime (automatically handled by Supabase)

### Local Development

1. **Start Supabase locally:**
```bash
supabase start
```

2. **Serve functions locally:**
```bash
supabase functions serve
```

3. **Test endpoints:**
```bash
# Test get-nigerian-foods
curl -X GET "http://localhost:54321/functions/v1/get-nigerian-foods?page=1&limit=5" \
  -H "x-api-key: test-api-key"

# Test get-food-by-id
curl -X GET "http://localhost:54321/functions/v1/get-food-by-id/your-food-id" \
  -H "x-api-key: test-api-key"
```

### Deployment

1. **Link to your Supabase project:**
```bash
supabase link --project-ref your-project-ref
```

2. **Deploy functions:**
```bash
# Deploy all functions
supabase functions deploy

# Deploy specific function
supabase functions deploy get-nigerian-foods
supabase functions deploy get-food-by-id
```

3. **Set environment variables:**
```bash
supabase secrets set SUPABASE_URL=your-supabase-url
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

## 📊 Database Schema Required

The Edge Functions expect the following database tables:

### `nigerian_foods` table
```sql
CREATE TABLE nigerian_foods (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  category TEXT,
  calories NUMERIC,
  protein NUMERIC,
  carbs NUMERIC,
  fats NUMERIC,
  fiber NUMERIC,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

### `api_keys` table
```sql
CREATE TABLE api_keys (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  key TEXT UNIQUE NOT NULL,
  user_id UUID REFERENCES auth.users(id),
  is_active BOOLEAN DEFAULT true,
  requests_made INTEGER DEFAULT 0,
  requests_limit INTEGER DEFAULT 1000,
  last_used_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

## 🔒 CORS Configuration

CORS is configured in [`_shared/cors.ts`](supabase/functions/_shared/cors.ts) to allow:
- All origins (`*`)
- Common HTTP methods (GET, POST, PUT, DELETE, OPTIONS)
- Required headers (authorization, x-api-key, content-type)

## 📝 Error Responses

All endpoints return consistent error responses:

```json
{
  "error": "Error message",
  "message": "Detailed error description (in development)"
}
```

**Common HTTP Status Codes:**
- `200` - Success
- `400` - Bad Request (missing parameters)
- `401` - Unauthorized (invalid/missing API key)
- `404` - Not Found (resource doesn't exist)
- `429` - Too Many Requests (usage limit exceeded)
- `500` - Internal Server Error

## 🎯 Features

- ✅ API key authentication
- ✅ Usage tracking and limits
- ✅ Pagination support
- ✅ Search and filtering
- ✅ CORS enabled
- ✅ Error handling
- ✅ TypeScript support
- ✅ Serverless architecture (runs on Deno at the edge)

## 📚 Additional Resources

- [Supabase Edge Functions Documentation](https://supabase.com/docs/guides/functions)
- [Deno Documentation](https://deno.land/manual)
- [Supabase JavaScript Client](https://supabase.com/docs/reference/javascript/introduction)
