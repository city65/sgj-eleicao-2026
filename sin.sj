
import { createClient } from
  "https://esm.sh/@supabase/supabase-js@2";

// CONEXÃO COM SEU SUPABASE
const SUPABASE_URL = "https://xuaadbkjgdvzbgsdzdec.supabase.co";

const SUPABASE_ANON_KEY =
  "sb_publishable_YODUMgfRCEox63DFK-9yvg_80hgWpU";

const supabase = createClient(
  SUPABASE_URL,
  SUPABASE_ANON_KEY
);

// ELEMENTOS DA PÁGINA
const form = document.getElementById("auth-form");
const emailInput = document.getElementById("email");
const passwordInput = document.getElementById("password");
const submitBtn = document.getElementById("submit-btn");
const toggleBtn = document.getElementById("toggle-btn");
const formTitle = document.getElementById("form-title");
const toggleText = document.getElementById("toggle-text");
const message = document.getElementById("message");
const loginArea = document.getElementById("login-area");
const dashboard = document.getElementById("dashboard");
const welcome = document.getElementById("welcome");
const accountInfo = document.getElementById("account-info");
const dashboardContent = document.getElementById("dashboard-content");
const logoutBtn = document.getElementById("logout-btn");

let isRegistering = false;

// TROCAR ENTRE LOGIN E CADASTRO
toggleBtn.addEventListener("click", () => {
  isRegistering = !isRegistering;

  formTitle.textContent = isRegistering
    ? "Criar minha conta"
    : "Entrar na conta";

  submitBtn.textContent = isRegistering
    ? "Criar conta"
    : "Entrar";

  toggleText.firstChild.textContent = isRegistering
    ? "Já tem conta? "
    : "Ainda não tem conta? ";

  toggleBtn.textContent = isRegistering
    ? "Fazer login"
    : "Criar conta";

  message.textContent = "";
});

// LOGIN E CADASTRO
form.addEventListener("submit", async (event) => {
  event.preventDefault();

  const email = emailInput.value.trim().toLowerCase();
  const password = passwordInput.value;

  message.textContent = "Aguarde...";
  submitBtn.disabled = true;

  try {
    if (isRegistering) {
      const { data, error } = await supabase.auth.signUp({
        email,
        password
      });

      if (error) throw error;

      if (!data.session) {
        message.textContent =
          "Conta criada! Confira seu e-mail para confirmar o cadastro antes de entrar.";
      } else {
        await openAccount(data.session.user);
      }

    } else {
      const { data, error } =
        await supabase.auth.signInWithPassword({
          email,
          password
        });

      if (error) throw error;

      await openAccount(data.user);
    }

  } catch (error) {
    message.textContent = "Erro: " + error.message;
  } finally {
    submitBtn.disabled = false;
  }
});

// IDENTIFICAR ADMINISTRADOR OU ALUNO
async function openAccount(user) {
  message.textContent = "Verificando sua conta...";

  const { data: isAdmin, error: adminError } =
    await supabase.rpc("is_admin");

  if (adminError) throw adminError;

  loginArea.hidden = true;
  dashboard.hidden = false;

  welcome.textContent = isAdmin
    ? "Bem-vindo, Administrador! 🎓"
    : "Bem-vindo à eleição! 🎓";

  accountInfo.textContent = user.email;

  if (isAdmin) {
    dashboardContent.innerHTML = `
      <h3>Painel administrativo</h3>
      <p>Você entrou como administrador do SGJ 2026.</p>
      <p>Em breve você poderá gerenciar alunos,
      candidatos e resultados por aqui.</p>
    `;
    return;
  }

  const { data: aluno, error } = await supabase
    .from("alunos")
    .select("aprovado, turma")
    .eq("id", user.id)
    .maybeSingle();

  if (error) throw error;

  if (!aluno || !aluno.aprovado) {
    dashboardContent.textContent =
      "Sua conta foi criada e está aguardando autorização da administração. Você poderá participar quando seu acesso for aprovado.";
    return;
  }

  dashboardContent.innerHTML = `
    <h3>Acesso autorizado!</h3>
    <p>Sua turma: ${escapeHTML(aluno.turma || "Não informada")}</p>
    <p>Bem-vindo à eleição dos Padrinhos e Madrinhas!</p>
  `;
}

// PROTEGER TEXTO EXIBIDO NA PÁGINA
function escapeHTML(value) {
  return String(value).replace(/[&<>"']/g, char => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#39;"
  })[char]);
}

// SAIR DA CONTA
logoutBtn.addEventListener("click", async () => {
  const { error } = await supabase.auth.signOut();

  if (error) {
    message.textContent = error.message;
    return;
  }

  dashboard.hidden = true;
  loginArea.hidden = false;
  form.reset();
  message.textContent = "";
});

// RESTAURAR SESSÃO QUANDO ABRIR O SITE
const { data: sessionData } =
  await supabase.auth.getSession();

if (sessionData.session) {
  try {
    await openAccount(sessionData.session.user);
  } catch (error) {
    message.textContent = error.message;
  }
}
