
// CONFIGURAÇÃO DO SUPABASE
const SUPABASE_URL = "https://xuaadbkjgdvzbgsdzdec.supabase.co";

// Mantenha aqui sua chave publicável atual
const SUPABASE_ANON_KEY = "sb_publishable_6eTl2raRB2TthvYVRNuqmw_TQK_WgsP";

// Inicializar Supabase
const supabaseClient = window.supabase.createClient(
  SUPABASE_URL,
  SUPABASE_ANON_KEY
);

// Verificar se o sistema foi inicializado
console.log("SGJ 2026: Supabase inicializado!");

document.addEventListener("DOMContentLoaded", () => {
  const app = document.getElementById("app");

  if (app) {
    app.innerHTML = `
      <h3>SGJ 2026</h3>
      <p id="connection-status">
        Sistema iniciado. Verificando conexão...
      </p>
    `;
  }

  verificarConexao();
});

// Testar acesso à tabela de candidatos
async function verificarConexao() {
  const status = document.getElementById("connection-status");

  try {
    const { data, error } = await supabaseClient
      .from("candidatos")
      .select("*")
      .limit(10);

    if (error) throw error;

    if (status) {
      status.textContent =
        "Conexão confirmada! Candidatos encontrados: " + data.length;
    }

    console.log("Consulta de candidatos realizada com sucesso.");
  } catch (error) {
    if (status) {
      status.textContent =
        "Não foi possível consultar os candidatos. Verifique as permissões do banco.";
    }

    console.error("Erro na consulta:", error.message);
  }
}
