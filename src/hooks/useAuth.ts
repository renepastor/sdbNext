"use client"

import { useState, useEffect } from "react"
import { createBrowserClient } from "@supabase/ssr"
import type { User } from "@supabase/supabase-js"

export function useAuth() {
  const [user, setUser] = useState<User | null>(null)
  const [isAuthReady, setIsAuthReady] = useState(false)

  const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL
  const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY

  if (!supabaseUrl || !supabaseAnonKey) {
    throw new Error("Missing Supabase environment variables")
  }

  const [supabase] = useState(() => createBrowserClient(supabaseUrl, supabaseAnonKey))

  useEffect(() => {
    // Get initial session
    const getInitialSession = async () => {
      try {
        const {
          data: { session },
          error,
        } = await supabase.auth.getSession()

        if (error) {
          console.error("Error getting session:", error)
        }

        setUser(session?.user ?? null)
        setIsAuthReady(true)
      } catch (error) {
        console.error("Error in getInitialSession:", error)
        setIsAuthReady(true)
      }
    }

    getInitialSession()

    // Listen for auth changes
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange(async (event, session) => {
      console.log("Auth state changed:", event, session?.user?.id)
      setUser(session?.user ?? null)
      setIsAuthReady(true)
    })

    return () => subscription.unsubscribe()
  }, [supabase])

  const handleLogin = async (email: string, password: string, provider?: string) => {
    try {
      if (provider === "google") {
        const { error } = await supabase.auth.signInWithOAuth({
          provider: "google",
          options: {
            redirectTo: process.env.NEXT_PUBLIC_DEV_SUPABASE_REDIRECT_URL || `${window.location.origin}/auth/callback`,
          },
        })
        if (error) throw error
      } else if (provider === "facebook") {
        const { error } = await supabase.auth.signInWithOAuth({
          provider: "facebook",
          options: {
            redirectTo: process.env.NEXT_PUBLIC_DEV_SUPABASE_REDIRECT_URL || `${window.location.origin}/auth/callback`,
          },
        })
        if (error) throw error
      } else {
        if (!email || !password) {
          throw new Error("Email y contraseña son requeridos")
        }

        const { error } = await supabase.auth.signInWithPassword({
          email: email.trim(),
          password,
        })
        if (error) throw error
      }
      return Promise.resolve()
    } catch (error) {
      console.error("Login error:", error)
      return Promise.reject(error)
    }
  }

  const handleSignUp = async (email: string, password: string, username: string) => {
    try {
      if (!email || !password || !username) {
        throw new Error("Todos los campos son requeridos")
      }

      const { error } = await supabase.auth.signUp({
        email: email.trim(),
        password,
        options: {
          emailRedirectTo:
            process.env.NEXT_PUBLIC_DEV_SUPABASE_REDIRECT_URL || `${window.location.origin}/auth/callback`,
          data: {
            username: username.trim(),
            full_name: username.trim(),
          },
        },
      })
      if (error) throw error
      return Promise.resolve()
    } catch (error) {
      console.error("Sign up error:", error)
      return Promise.reject(error)
    }
  }

  const handleLogout = async () => {
    try {
      const { error } = await supabase.auth.signOut()
      if (error) throw error
    } catch (error) {
      console.error("Logout error:", error)
      throw error
    }
  }

  const handleGuestLogin = async () => {
    try {
      const timestamp = Date.now()
      const randomSuffix = Math.random().toString(36).substring(2, 8)
      const guestEmail = `guest_${timestamp}_${randomSuffix}@tingo.app`

      const guestPassword = `guest_${timestamp}_${randomSuffix}`

      const { error } = await supabase.auth.signUp({
        email: guestEmail,
        password: guestPassword,
        options: {
          data: {
            username: `Invitado_${timestamp.toString().slice(-4)}`,
            full_name: "Usuario Invitado",
            is_guest: true,
          },
        },
      })
      if (error) throw error
      return Promise.resolve()
    } catch (error) {
      console.error("Guest login error:", error)
      return Promise.reject(error)
    }
  }

  return {
    user,
    userId: user?.id || null,
    isAuthReady,
    handleLogin,
    handleSignUp,
    handleLogout,
    handleGuestLogin,
    supabase,
  }
}
