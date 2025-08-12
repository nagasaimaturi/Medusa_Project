import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";

export async function GET(
  req: MedusaRequest,
  res: MedusaResponse
) {
  console.log('🚀 TEST ENDPOINT HIT!');
  return res.json({ 
    success: true,
    message: "Test endpoint is working!", 
    timestamp: new Date().toISOString()
  });
}

export const CORS = false
