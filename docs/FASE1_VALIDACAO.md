# MEU CAPITAL 2.0 — estrutura segura desde o início

## Objetivo

Esta fase prepara o aplicativo para receber os primeiros usuários sem compartilhar dados financeiros entre contas. Foi informado que ainda não existem usuários nem dados importantes no Supabase; portanto, o foco é criar uma estrutura inicial segura, não migrar dados antigos.

## Alterações no aplicativo

- O modo demonstração usa armazenamento local separado e não sincroniza com o Supabase.
- Os dados de uma conta autenticada ficam em uma chave local namespaced pelo ID do usuário.
- Uma conta nova recebe uma estrutura financeira vazia; dados genéricos antigos do navegador não são importados para a conta.
- O payload vindo do Supabase, do modo demonstração ou de um arquivo de backup passa por validação estrutural antes de ser usado.
- Antes de gravar, o aplicativo confirma que a sessão autenticada ainda pertence ao usuário associado ao snapshot.
- A gravação em nuvem usa o ID do usuário como chave de conflito. As políticas RLS são a barreira real de autorização; o filtro no frontend não é tratado como segurança.

## Estrutura Supabase

Arquivo: `supabase/migrations/20261222_initial_secure_schema.sql`

O conteúdo foi substituído por uma migração inicial idempotente que:
- cria `public.user_financial_data` com uma linha por usuário;
- vincula `user_id` a `auth.users(id)` com exclusão em cascata quando uma conta Auth é removida;
- exige payload JSON do tipo objeto;
- habilita e força RLS;
- concede operações somente ao papel `authenticated`;
- cria políticas separadas para SELECT, INSERT, UPDATE e DELETE, sempre exigindo `auth.uid() = user_id`;
- atualiza `updated_at` no servidor.

A migração não cria usuários, não contém dados pessoais e não usa chave administrativa. Execute-a manualmente no SQL Editor do projeto Supabase. A execução real ainda não foi feita por esta revisão.

## Verificações após executar o SQL

1. A primeira consulta deve retornar `rls_enabled = true` e `rls_forced = true`.
2. A lista de políticas deve mostrar as quatro operações e todas devem restringir o acesso ao próprio `auth.uid()`.
3. A contagem inicial deve ser zero se nenhuma conta já tiver criado dados financeiros.
4. Não exponha nem compartilhe a chave `service_role`. A chave publishable/anon usada no frontend não substitui RLS.
5. Nas configurações de Auth, mantenha confirmação de e-mail habilitada e configure URLs de redirecionamento apenas para os domínios usados pelo app.

## Testes obrigatórios antes de publicar

- Criar duas contas de teste diferentes.
- Em cada conta, criar um lançamento com descrição claramente diferente.
- Confirmar que cada conta só enxerga seu próprio registro, inclusive alternando contas no mesmo navegador.
- Tentar consultar/alterar a linha de outra conta pela API autenticada: a operação deve ser bloqueada pela RLS.
- Testar o modo demonstração e confirmar que seus dados não aparecem em nenhuma conta.
- Testar cadastro com confirmação de e-mail, login, logout, recuperação e alteração de senha.
- Testar sincronização offline/online e alternância de conta durante uma gravação.
- Testar importação de backup válido e inválido.
- Testar exclusão somente com contas descartáveis, depois de validar exportação.

## Estado desta fase

- As alterações estão em branch separada, sem mesclar na `main`.
- A sintaxe dos scripts pode ser validada localmente, mas ainda é necessário testar no navegador e no projeto Supabase.
- A migração SQL está preparada, mas não foi executada.
- Não há confirmação de que as políticas estejam ativas no projeto até que o SQL seja executado e as consultas de verificação sejam conferidas.

## Critério de liberação

Não publicar para usuários reais até concluir a migração, verificar RLS e passar os testes com duas contas independentes. A segurança não deve depender de esconder botões ou filtrar registros apenas no JavaScript: o banco precisa negar acesso cruzado.
