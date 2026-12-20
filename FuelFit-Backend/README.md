# 🍲 Nigerian Foods API - FuelFit Backend

The backend for FuelFit and a hosted API for the **FuelFit Nigerian Food Database**, built with Supabase Edge Functions.

**The data is open.** The Nigerian food database is published under [CC BY 4.0](../LICENSE-DATA.md): download [`nigerian_foods_production.json`](../nigerian_foods_production.json) and use it for anything, including commercial apps, as long as you credit FuelFit. The hosted API is a convenience on top: a fast, always-updated way to query the data without hosting it yourself, with a free tier and paid tiers for heavier use.

## 🌟 Features

- **Comprehensive Food Database** - Extensive collection of Nigerian foods with detailed nutritional information
- **RESTful API** - Clean, well-documented API endpoints
- **API Key Authentication** - Secure access with usage tracking
- **Pagination & Filtering** - Efficient data retrieval with search capabilities
- **Serverless Architecture** - Runs on Deno at the edge for low latency globally
- **Usage Tracking** - Built-in request counting for monetization
- **CORS Enabled** - Ready for web applications
- **TypeScript** - Type-safe code with full TypeScript support

## 📁 Project Structure

```
FuelFit-Backend/
├── supabase/
│   ├── functions/
│   │   ├── get-nigerian-foods/
│   │   │   └── index.ts          # Get all foods with pagination
│   │   ├── get-food-by-id/
│   │   │   └── index.ts          # Get specific food by ID
│   │   ├── _shared/
│   │   │   └── cors.ts           # Shared CORS configuration
│   │   └── README.md             # API documentation
│   ├── migrations/               # Database schema
│   └── config.toml               # Supabase configuration
└── README.md                     # This file

The food database itself lives at the repository root: ../nigerian_foods_production.json
```

## 🚀 Quick Start

### Prerequisites

- [Supabase Account](https://supabase.com)
- [Supabase CLI](https://supabase.com/docs/guides/cli) installed
- Node.js 16+ (for local development)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Davidobi21/FuelFit
   cd FuelFit/FuelFit-Backend
   ```

2. **Install Supabase CLI:**
   ```bash
   npm install -g supabase
   ```

3. **Login to Supabase:**
   ```bash
   supabase login
   ```

4. **Link to your project:**
   ```bash
   supabase link --project-ref your-project-ref
   ```

5. **Deploy functions:**
   ```bash
   supabase functions deploy
   ```

## 📖 API Documentation

### Base URL
```
https://[your-project-ref].supabase.co/functions/v1
```

### Authentication
All endpoints require an API key in the request header:
```
x-api-key: your-api-key-here
```

### Endpoints

#### 1. Get All Nigerian Foods
```http
GET /get-nigerian-foods
```

**Query Parameters:**
- `page` (optional) - Page number (default: 1)
- `limit` (optional) - Items per page (default: 20)
- `category` (optional) - Filter by category
- `search` (optional) - Search in name and description

**Example:**
```bash
curl -X GET "https://your-project.supabase.co/functions/v1/get-nigerian-foods?page=1&limit=10" \
  -H "x-api-key: your-api-key"
```

**Response:**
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

#### 2. Get Food by ID
```http
GET /get-food-by-id/{id}
```

**Example:**
```bash
curl -X GET "https://your-project.supabase.co/functions/v1/get-food-by-id/food-uuid" \
  -H "x-api-key: your-api-key"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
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

For complete API documentation, see [`supabase/functions/README.md`](supabase/functions/README.md).

## 🗄️ Database Schema

### nigerian_foods Table
```sql
- id (UUID, Primary Key)
- name (TEXT)
- description (TEXT)
- category (TEXT)
- calories (NUMERIC)
- protein (NUMERIC)
- carbs (NUMERIC)
- fats (NUMERIC)
- fiber (NUMERIC)
- vitamins (JSONB)
- minerals (JSONB)
- serving_size (TEXT)
- ingredients (TEXT[])
- preparation_time (INTEGER)
- cooking_time (INTEGER)
- difficulty_level (TEXT)
- region (TEXT)
- is_vegetarian (BOOLEAN)
- is_vegan (BOOLEAN)
- allergens (TEXT[])
- image_url (TEXT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

### api_keys Table
```sql
- id (UUID, Primary Key)
- key (TEXT, Unique)
- user_id (UUID, Foreign Key)
- tier (TEXT) - 'free', 'basic', 'premium', 'enterprise'
- is_active (BOOLEAN)
- requests_made (INTEGER)
- requests_limit (INTEGER)
- last_used_at (TIMESTAMP)
- expires_at (TIMESTAMP)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

## 💰 Hosted API Plans

The data is free to download and use under CC BY 4.0. The plans below are for the **hosted API**: you pay for the convenience, uptime, updates and higher limits, not for the data itself.

| Tier | Requests/Month | Price | Features |
|------|----------------|-------|----------|
| **Free** | 1,000 | $0 | Basic access, rate limited |
| **Basic** | 10,000 | $9/mo | Higher limits, email support |
| **Premium** | 100,000 | $49/mo | Priority support, webhooks |
| **Enterprise** | Unlimited | Custom | SLA, dedicated support, custom features |

### Implementation
- API key validation on every request
- Usage tracking in `api_keys` table
- Automatic limit enforcement
- Integration with payment providers (Stripe, PayPal)

## 🛠️ Development

### Local Testing

1. **Start Supabase locally:**
   ```bash
   supabase start
   ```

2. **Serve functions:**
   ```bash
   supabase functions serve
   ```

3. **Test endpoints:**
   ```bash
   curl -X GET "http://localhost:54321/functions/v1/get-nigerian-foods" \
     -H "x-api-key: test-key"
   ```

### Environment Variables

The following are automatically available in Supabase Edge Functions:
- `SUPABASE_URL` - Your project URL
- `SUPABASE_SERVICE_ROLE_KEY` - Service role key
- `SUPABASE_ANON_KEY` - Anonymous key

## 📊 Monitoring & Analytics

### View Function Logs
```bash
supabase functions logs get-nigerian-foods --tail
```

### Track API Usage
```sql
SELECT 
  key,
  tier,
  requests_made,
  requests_limit,
  (requests_made::float / requests_limit * 100) as usage_percentage
FROM api_keys
WHERE is_active = true
ORDER BY requests_made DESC;
```

## 🔒 Security

- **API Key Authentication** - Required for all endpoints
- **Row Level Security (RLS)** - Database-level access control
- **Rate Limiting** - Prevents abuse
- **CORS Configuration** - Controlled cross-origin access
- **Environment Variables** - Secure credential management

## 🌐 CORS Configuration

CORS is enabled for all origins. To restrict to specific domains, modify [`supabase/functions/_shared/cors.ts`](supabase/functions/_shared/cors.ts):

```typescript
export const corsHeaders = {
  'Access-Control-Allow-Origin': 'https://yourdomain.com',
  // ... other headers
};
```

## 📈 Scaling

Supabase Edge Functions automatically scale based on demand:
- **Global Distribution** - Functions run at the edge, close to users
- **Auto-scaling** - Handles traffic spikes automatically
- **Connection Pooling** - Efficient database connections
- **CDN Integration** - Fast static asset delivery

## 🐛 Troubleshooting

### Common Issues

1. **API Key Not Working**
   - Verify key exists in database
   - Check `is_active` status
   - Ensure usage limit not exceeded

2. **CORS Errors**
   - Check CORS headers in response
   - Verify origin is allowed
   - Ensure preflight requests handled

3. **Function Deployment Fails**
   - Check TypeScript syntax
   - Verify Supabase CLI is up to date
   - Review function logs

## 📚 Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Edge Functions Guide](https://supabase.com/docs/guides/functions)
- [Deno Documentation](https://deno.land/manual)
- [API Best Practices](https://supabase.com/docs/guides/api)

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

- **Backend code** (this folder): [MIT License](LICENSE).
- **Nigerian food database**: [CC BY 4.0](../LICENSE-DATA.md).
- Data the API serves from other sources keeps its own license: USDA FoodData Central data is public domain; Open Food Facts data is under the [Open Database License (ODbL)](https://opendatacommons.org/licenses/odbl/).

## 🎯 Roadmap

- [ ] Add more Nigerian foods to database
- [ ] Implement webhook support
- [ ] Create client SDKs (JavaScript, Python, PHP)
- [ ] Add GraphQL endpoint
- [ ] Implement caching layer
- [ ] Add meal planning endpoints
- [ ] Create admin dashboard
- [ ] Add recipe endpoints
- [ ] Implement user favorites
- [ ] Add nutritional recommendations

## 📞 Support

For support:
- 📧 Email: support@fuelfit.com
- 📖 Documentation: [Link to docs]
- 💬 Discord: [Link to community]

## 🙏 Acknowledgments

- Nigerian food database: original work for FuelFit
- Packaged-food data: [USDA FoodData Central](https://fdc.nal.usda.gov) and [Open Food Facts](https://world.openfoodfacts.org)
- Built with [Supabase](https://supabase.com)
- Powered by [Deno](https://deno.land)

---

**Made with ❤️ for Nigerian food lovers and health enthusiasts**
