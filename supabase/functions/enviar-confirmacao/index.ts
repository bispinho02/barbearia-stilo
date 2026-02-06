import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

serve(async (req) => {
  // 1. Evita erro de requisição vazia ou método errado (CORS/Preflight)
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: { 'Access-Control-Allow-Origin': '*' } })
  }

  try {
    const payload = await req.json()
    // O Supabase Webhook envia os dados dentro de 'record'
    const record = payload.record 

    if (!record || !record.cliente_email) {
      throw new Error("Dados do agendamento ou e-mail do cliente não encontrados.")
    }

    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `re_TjivcJ8w_NMaNxyvC5D3DisRhnfhtG3CX`, // TROQUE PELA SUA CHAVE REAL
      },
      body: JSON.stringify({
        from: "Barbearia <onboarding@resend.dev>",
        to: [record.cliente_email],
        subject: "Agendamento Confirmado! ✂️",
        html: `
          <div style="font-family: sans-serif; color: #333;">
            <h1>Olá, ${record.cliente_nome}!</h1>
            <p>Seu agendamento foi realizado com sucesso.</p>
            <hr>
            <p><strong>📅 Data:</strong> ${new Date(record.data_hora).toLocaleString('pt-BR')}</p>
            <p><strong>💈 Serviço:</strong> ${record.servico_nome}</p>
            <br>
            <p>Aguardamos você!</p>
          </div>
        `,
      }),
    })

    const responseData = await res.json()

    return new Response(JSON.stringify(responseData), {
      status: 200,
      headers: { "Content-Type": "application/json" },
    })

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 400,
      headers: { "Content-Type": "application/json" },
    })
  }
})

function serve(arg0: (req: any) => Promise<Response>) {
  throw new Error("Function not implemented.")
}
