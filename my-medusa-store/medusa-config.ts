import { loadEnv, defineConfig } from "@medusajs/framework/utils"

loadEnv(process.env.NODE_ENV || "development", process.cwd())

module.exports = defineConfig({
  projectConfig: {
    http: {
      storeCors: process.env.STORE_CORS || "*",
      adminCors: process.env.ADMIN_CORS || "*", 
      authCors: process.env.AUTH_CORS || "*",
      jwtSecret: process.env.JWT_SECRET || "supersecretjwttokenforyourecommerceapp",
      cookieSecret: process.env.COOKIE_SECRET || "supersecretcookiesecretforyourecommerceapp",
    },  
    databaseDriverOptions: {
      ssl: false,
      sslmode: "disable",
    },
    databaseUrl: process.env.DATABASE_URL || "postgres://postgres:subbu2051@localhost:5432/medusa-store",
    redisUrl: process.env.REDIS_URL || "redis://localhost:6379",
  },
})
