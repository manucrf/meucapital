# MEU CAPITAL 2.0 — Fase 1: validação antes da publicação

## Regra de segurança

Não mesclar esta branch na branch principal nem ativar a publicação até que os testes abaixo sejam concluídos. As alterações desta branch não executam migração automática no banco Supabase.

## Pré-requisitos

1. Confirmar acesso administrativo ao projeto Supabase correto.
2. Fazer exportação/backup do banco pelo Supabase antes de qualquer mudança.
3. Executar manualmente `supabase/migrations/20261222_backup_preventivo.sql` no SQL Editor.
4. Conferir se `source_rows` e `backup_rows` são iguais e registrar a contagem.
5. Confirmar que RLS está habilitado e que as políticas permitem acesso somente ao próprio `auth.uid()`.
6. Não apagar, truncar, renomear ou substituir a tabela `public.user_financial_data`.

## Testes de preservação

- Entrar com uma conta já existente e confirmar que o payload carregado é idêntico ao da linha dessa conta.
- Entrar com outra conta no mesmo navegador e confirmar que nenhum dado da primeira conta aparece.
- Confirmar que a chave local da conta é namespaced por user_id.
- Confirmar que o modo demonstração usa armazenamento separado.
- Confirmar que dados locais legados sem vínculo de usuário não são enviados automaticamente à nuvem.
- Confirmar que o arquivo legado `meuCapitalData` continua preservado para eventual migração manual.

## Testes de escrita e sincronização

- Criar um lançamento de teste em conta de homologação.
- Confirmar salvamento local imediato.
- Confirmar atualização da linha da conta correta em `user_financial_data`.
- Desconectar a rede antes do salvamento e verificar que o status indica pendência/falha sem remover o registro local.
- Reconectar e confirmar a sincronização.
- Trocar de conta logo após salvar e confirmar que o snapshot pendente não é gravado na conta seguinte.
- Não usar contas com dados financeiros reais para simular exclusão ou importação.

## Testes de backup

- Exportar um backup JSON e validar que contém `format`, `version`, `exportedAt` e `data`.
- Importar um arquivo inválido e confirmar que nada muda.
- Importar backup válido em uma conta de homologação e conferir os totais.
- Antes de testar limpeza, confirmar que o snapshot local pré-limpeza foi criado.
- Não testar a limpeza em contas com dados reais.

## Testes de cache/PWA

- Instalar a versão de homologação.
- Publicar apenas em ambiente de teste ou usar a branch de prévia.
- Confirmar que o Service Worker usa `meu-capital-v14`.
- Confirmar que só caches com prefixo `meu-capital-` são removidos.
- Confirmar que requisições para Supabase/CDN não são interceptadas.
- Testar atualização online e fallback offline.
- Confirmar que uma resposta HTTP malsucedida não substitui o cache válido.

## Critérios para aprovação

A Fase 1 só pode ser aprovada quando:
- os registros existentes forem preservados;
- não houver mistura de dados entre usuários;
- os testes de autenticação passarem;
- os testes de sincronização passarem;
- o backup for verificável;
- o Service Worker atualizar sem afetar outros caches;
- a interface mantiver a identidade vinho/rosa do MEU CAPITAL.

## Limitações desta revisão

A validação de sintaxe JavaScript foi feita para os scripts alterados. Não foi executado teste de ponta a ponta no navegador nem acesso administrativo ao Supabase. A integridade real dos registros e as políticas ativas precisam ser verificadas no projeto Supabase antes da publicação.
