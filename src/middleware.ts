import { updateSession } from "@/lib/supabase/middleware"
import type { NextRequest } from "next/server"

export const runtime = 'nodejs'

export async function middleware(request: NextRequest) {
  return await updateSession(request)
}

export const config = {
  matcher: [
    /*
     * Match all request paths except:
     * - _next/static (static files)
     * - _next/image (image optimization files)
     * - favicon.ico (favicon file)
     * - images - .svg, .png, .jpg, .jpeg, .gif, .webp
     * Feel free to modify this pattern to include more paths.
     */
    "/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)",
  ],
}
/*
import { NextRequest, NextResponse } from 'next/server'

const PUBLIC_PATHS = ['/', '/auth/login', '/favicon.ico', '/_next/']

export function middleware(req: NextRequest) {
  const { pathname } = req.nextUrl
  
  console.log("------------------------------------------------------------>>", pathname)
  if (PUBLIC_PATHS.some(p => pathname.startsWith(p)) && ) return NextResponse.next()

  const hasToken = !!req.cookies.get('sb-access-token') || !!req.cookies.get('supabase-auth-token') || !!req.cookies.get('sb:token')
  console.log("------------------------------------------------------------>>", hasToken)
  console.log(req.cookies.get('sb-access-token'), req.cookies.get('supabase-auth-token'), req.cookies.get('sb:token'))

  if (!hasToken) {
    const url = req.nextUrl.clone()
    url.pathname = '/auth/login'
    return NextResponse.redirect(url)
  }
  return NextResponse.next()
}

export const config = {
  matcher: ['/promp/:path*']
}
*/
