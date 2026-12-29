# Life planner: sign-in setup / configurar o login

## English

The app now has accounts: email and password, plus a 6-digit code from an authenticator app (two-step verification). Accounts and records live in a free Supabase project. Setup takes about 10 minutes and you can do it all on the iPhone.

1. **Create the project.** Go to supabase.com, sign up free, tap **New project**. Name it `life-planner`, choose the **Sydney** region, create a database password (keep it somewhere safe), then create the project.
2. **Make the table.** Open **SQL Editor** > **New query**. Paste everything from `supabase-setup.sql` (in this repo) and tap **Run**. It should say "Success. No rows returned".
3. **Email settings.** Open **Authentication** > **Sign In / Providers** > **Email**. Leave Email on and turn **Confirm email** off, then save. (Supabase's free email only reaches you, the project owner, so friends couldn't confirm their address otherwise.)
4. **Web address.** Open **Authentication** > **URL Configuration**. Set **Site URL** to `https://luccasazvd.github.io/life-planner/` and add the same address under **Redirect URLs**. Save.
5. **Connect the app.** Tap **Connect** at the top of the project (or **Project Settings** > **API Keys**). Copy the **Project URL** and the **Publishable key** (`sb_publishable_...`). On GitHub, open `config.js`, tap the pencil, paste the two values between the quotes and commit. Never use the secret key here.
6. **Use it.** Wait a minute or two, open https://luccasazvd.github.io/life-planner/ in Safari, tap Share > Add to Home Screen, open the app from the icon, create your account and follow the steps to add it to your authenticator app.

**Good to know**
- Password reset emails only reach your own email until you add your own email sender (Authentication > Emails > SMTP Settings, for example with Brevo or Resend, both free).
- If someone loses their authenticator app: Supabase > Authentication > Users > open the person > remove their MFA factor. Next sign-in asks them to set it up again.
- To stop new sign-ups later: Authentication > Sign In / Providers > turn off "Allow new users to sign up".
- Records saved on the phone before this update are offered for moving into your account on first sign-in.

**Update 2: Meds, Calendar, Highlights, Social and sharing**
After uploading this version, open Supabase › SQL Editor › New query, paste everything from `supabase-update-2.sql` and tap Run. Everything else works without it, but sharing needs it. Then, in the app, go to Settings › Sharing and invite the other person's email. They accept it in their own Settings.

## Português

O app agora tem contas: e-mail e senha, mais um código de 6 dígitos de um app autenticador (verificação em duas etapas). As contas e os registros ficam num projeto grátis do Supabase. Leva uns 10 minutos e dá para fazer tudo pelo iPhone.

1. **Crie o projeto.** Entre em supabase.com, crie uma conta grátis e toque em **New project**. Nome `life-planner`, região **Sydney**, crie uma senha do banco de dados (guarde bem) e crie o projeto.
2. **Crie a tabela.** Abra **SQL Editor** > **New query**. Cole todo o conteúdo de `supabase-setup.sql` (neste repositório) e toque em **Run**. Deve aparecer "Success. No rows returned".
3. **E-mail.** Abra **Authentication** > **Sign In / Providers** > **Email**. Deixe o Email ligado e desligue **Confirm email**, depois salve. (O e-mail grátis do Supabase só chega para você, dono do projeto; sem isso os amigos não conseguiriam confirmar o e-mail.)
4. **Endereço.** Abra **Authentication** > **URL Configuration**. Em **Site URL** coloque `https://luccasazvd.github.io/life-planner/` e adicione o mesmo endereço em **Redirect URLs**. Salve.
5. **Conecte o app.** Toque em **Connect** no topo do projeto (ou **Project Settings** > **API Keys**). Copie a **Project URL** e a **Publishable key** (`sb_publishable_...`). No GitHub, abra `config.js`, toque no lápis, cole os dois valores entre as aspas e faça o commit. Nunca use a secret key aqui.
6. **Use.** Espere um ou dois minutos, abra https://luccasazvd.github.io/life-planner/ no Safari, toque em Compartilhar > Adicionar à Tela de Início, abra o app pelo ícone, crie sua conta e siga os passos para adicioná-la ao app autenticador.

**Bom saber**
- O e-mail de redefinir senha só chega no seu próprio e-mail até você configurar um remetente próprio (Authentication > Emails > SMTP Settings, por exemplo Brevo ou Resend, ambos grátis).
- Se alguém perder o app autenticador: Supabase > Authentication > Users > abra a pessoa > remova o fator MFA. No próximo login o app pede para configurar de novo.
- Para bloquear novos cadastros depois: Authentication > Sign In / Providers > desligue "Allow new users to sign up".
- Registros salvos no celular antes desta atualização podem ser movidos para a sua conta no primeiro login.

**Atualização 2: Remédios, Calendário, Destaques, Social e compartilhamento**
Depois de enviar esta versão, abra Supabase › SQL Editor › New query, cole todo o conteúdo de `supabase-update-2.sql` e toque em Run. O resto funciona sem isso, mas o compartilhamento precisa dele. Depois, no app, vá em Ajustes › Compartilhar e convide o e-mail da outra pessoa. Ela aceita nos Ajustes dela.
