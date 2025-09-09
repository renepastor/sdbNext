import { createServerClient } from "@supabase/ssr"
import { NextResponse, type NextRequest } from "next/server"

export async function updateSession(request: NextRequest) {
  let supabaseResponse = NextResponse.next({
    request,
  })

  // Con Fluid Computing, no coloque este cliente en 
  // una variable de entorno global. Cree siempre una nueva en cada solicitud.
  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll()
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value }) => request.cookies.set(name, value))
          supabaseResponse = NextResponse.next({
            request,
          })
          cookiesToSet.forEach(({ name, value, options }) => supabaseResponse.cookies.set(name, value, options))
        },
      },
    },
  )
  // No ejecute código entre createServerClient y superbase.auth.getUser(). 
  // Un simple error podría dificultar 
  // la depuración de problemas de cierre de sesión aleatorio de los usuarios.
  // IMPORTANTE: Si elimina getUser() y utiliza la renderización del 
  // lado del servidor con el cliente Superbase, es posible que sus usuarios cierren sesión aleatoriamente.

  const {
    data: { user },
  } = await supabase.auth.getUser()
  // Permitir el acceso a las páginas de autenticación y a la página de inicio sin autenticación
  if (!user && !request.nextUrl.pathname.startsWith("/auth") && request.nextUrl.pathname !== "/") {
    // Sin usuario, potencialmente responder redirigiendo al usuario a la página de inicio de sesión
    const url = request.nextUrl.clone()
    url.pathname = "/auth/login"
    return NextResponse.redirect(url)
  }
  // IMPORTANTE: *Debe* devolver el objeto superbaseResponse tal como está.
  return supabaseResponse
}
