# Dama do Ouro

App Android (Flutter) do Dama do Ouro.

## Instalar ou atualizar pelo celular (link do WhatsApp)

A cada push na `main` com build aprovada, o CI gera um APK assinado com a chave de release e publica uma release pública em [dama-do-ouro-releases](https://github.com/Elienaldo/dama-do-ouro-releases/releases). A versão sobe sozinha: `v1.0.<número do run>`.

O link da versão mais recente é sempre o mesmo:

```
https://github.com/Elienaldo/dama-do-ouro-releases/releases/latest/download/dama-do-ouro.apk
```

### Como enviar e instalar

1. Copie o link acima e mande no WhatsApp (pode ser para você mesmo).
2. No celular Android, toque no link. O Chrome baixa o arquivo `dama-do-ouro.apk`, sem login.
3. Toque no aviso de download concluído para abrir o APK.
4. **Primeira vez:** o Android pede para permitir "instalar apps desconhecidos" para o Chrome (ou o app que abriu o arquivo). Permita e volte.
5. Toque em **Instalar** (primeira vez) ou **Atualizar** (versões seguintes). Se o Play Protect avisar que o app não é verificado, toque em "Instalar assim mesmo".

### Por que atualiza por cima

- Todo APK é assinado com a mesma chave de release (`CN=Dama do Ouro`), então o Android aceita a atualização sem desinstalar e mantém os dados.
- O número de build sobe a cada run, então a versão nova é sempre maior que a instalada.
- Um APK assinado com outra chave (por exemplo, de debug) não atualiza por cima: é preciso desinstalar antes.

### Observação

O link é público: qualquer pessoa com ele consegue baixar o APK. O código-fonte continua privado.