import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";

export async function GET(
  req: MedusaRequest,
  res: MedusaResponse
) {
  console.log('🔥 Custom endpoint called with query:', req.query);
  
  // Handle static file requests
  if (req.query.static) {
    console.log('📁 Static file request received:', req.query.static);
    
    try {
      const filePath = req.query.static as string;
      console.log('📁 Processing static file:', filePath);
      
      // Security: Prevent directory traversal
      const safePath = filePath.replace(/\.\./g, '');
      console.log('📁 Safe path:', safePath);
      
      const fs = require('fs');
      const path = require('path');
      
      // Look for the file in common locations
      const possiblePaths = [
        path.join(process.cwd(), 'static', safePath),
        path.join(process.cwd(), 'uploads', safePath),
        path.join(process.cwd(), 'public', safePath),
        path.join(process.cwd(), safePath),
      ];
      
      console.log('📁 Checking paths:', possiblePaths);
      
      let actualFilePath = null;
      
      for (const checkPath of possiblePaths) {
        try {
          const stats = fs.statSync(checkPath);
          if (stats.isFile()) {
            actualFilePath = checkPath;
            console.log('📁 Found file at:', actualFilePath);
            break;
          }
        } catch (error) {
          console.log('📁 Not found at:', checkPath);
          continue;
        }
      }
      
      if (!actualFilePath) {
        console.log('❌ File not found:', safePath);
        return res.status(404).json({ error: 'File not found', path: safePath, searchedPaths: possiblePaths });
      }
      
      const fileBuffer = fs.readFileSync(actualFilePath);
      console.log('📁 File read successfully, size:', fileBuffer.length);
      
      // Determine content type
      const ext = path.extname(actualFilePath).toLowerCase();
      let contentType = 'application/octet-stream';
      
      switch (ext) {
        case '.jpg':
        case '.jpeg':
          contentType = 'image/jpeg';
          break;
        case '.png':
          contentType = 'image/png';
          break;
        case '.gif':
          contentType = 'image/gif';
          break;
        case '.webp':
          contentType = 'image/webp';
          break;
        default:
          contentType = 'application/octet-stream';
      }
      
      console.log('📁 Content type:', contentType);
      
      // Set CORS headers first
      res.setHeader('Access-Control-Allow-Origin', '*');
      res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
      res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Accept, x-publishable-api-key');
      res.setHeader('Access-Control-Allow-Credentials', 'false');
      
      // Set content headers
      res.setHeader('Content-Type', contentType);
      res.setHeader('Content-Length', fileBuffer.length.toString());
      res.setHeader('Cache-Control', 'public, max-age=3600');
      
      console.log('✅ Serving static file via custom route:', actualFilePath, 'Size:', fileBuffer.length);
      return res.status(200).send(fileBuffer);
      
    } catch (error) {
      console.error('🚨 Error serving static file:', error);
      return res.status(500).json({ error: 'Internal server error', message: error.message });
    }
  }
  
  // Handle image proxy requests
  if (req.query.url) {
    try {
      const imageUrl = decodeURIComponent(req.query.url as string);
      console.log('🖼️ Proxying image request for:', imageUrl);
      
      // Validate the URL is from allowed domains
      const allowedDomains = [
        'medusa-public-images.s3.eu-west-1.amazonaws.com',
        's3.amazonaws.com',
        'amazonaws.com'
      ];
      
      const url = new URL(imageUrl);
      const isAllowed = allowedDomains.some(domain => 
        url.hostname.includes(domain) || url.hostname.endsWith(domain)
      );
      
      if (!isAllowed) {
        console.log('❌ Domain not allowed:', url.hostname);
        return res.status(403).json({ 
          error: 'Domain not allowed',
          domain: url.hostname 
        });
      }
      
      // Fetch the image
      const response = await fetch(imageUrl, {
        headers: {
          'User-Agent': 'Medusa-Store/1.0',
          'Accept': 'image/webp,image/apng,image/*,*/*;q=0.8',
        }
      });
      
      if (!response.ok) {
        console.log('❌ Failed to fetch image:', response.status, response.statusText);
        return res.status(response.status).json({ 
          error: 'Failed to fetch image',
          status: response.status,
          statusText: response.statusText
        });
      }
      
      const contentType = response.headers.get('content-type') || 'image/png';
      const imageBuffer = await response.arrayBuffer();
      
      console.log('✅ Successfully proxied image, size:', imageBuffer.byteLength, 'bytes');
      
      // Set proper headers for image response
      res.setHeader('Content-Type', contentType);
      res.setHeader('Content-Length', imageBuffer.byteLength.toString());
      res.setHeader('Cache-Control', 'public, max-age=3600'); // Cache for 1 hour
      res.setHeader('Access-Control-Allow-Origin', '*');
      res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
      res.setHeader('Access-Control-Allow-Headers', 'Content-Type, x-publishable-api-key, Authorization, Accept');
      res.setHeader('Access-Control-Allow-Credentials', 'true');
      res.setHeader('Access-Control-Max-Age', '86400');
      
      return res.status(200).send(Buffer.from(imageBuffer));
      
    } catch (error) {
      console.error('🚨 Error proxying image:', error);
      return res.status(500).json({ 
        error: 'Internal server error',
        message: error instanceof Error ? error.message : 'Unknown error'
      });
    }
  }
  
  // Default response for non-proxy requests
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, x-publishable-api-key, Authorization, Accept');
  
  return res.json({ 
    message: "Custom endpoint working", 
    timestamp: new Date().toISOString(),
    query: req.query,
    endpoints: {
      imageProxy: "?url=<encoded_image_url>"
    }
  });
}

export async function OPTIONS(
  req: MedusaRequest,
  res: MedusaResponse
) {
  res.setHeader("Access-Control-Allow-Origin", "*")
  res.setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, x-publishable-api-key, Authorization, Accept")
  res.setHeader("Access-Control-Max-Age", "86400")
  return res.status(200).end()
}

export const CORS = {
  origin: true,
  credentials: true
}
