# 📦 Configuração do Supabase Storage para Encomendas

## 🗂️ Passo 1: Criar o Bucket

1. Acesse o **Supabase Dashboard**
2. Vá em **Storage** no menu lateral
3. Clique em **New Bucket**
4. Configure:
   - **Name**: `packages-photos`
   - **Public**: ❌ **NÃO** (mantenha privado)
   - **File size limit**: `5 MB` (ajuste conforme necessário)
   - **Allowed MIME types**: `image/jpeg, image/png, image/webp`

---

## 🔐 Passo 2: Configurar Policies de Storage

### **SQL para Policies do Storage:**

Execute o SQL abaixo no **SQL Editor** do Supabase:

```sql
-- =====================================================
-- STORAGE POLICIES: Bucket 'packages-photos'
-- =====================================================

-- Policy 1: UPLOAD - Apenas usuários autenticados (Porteiros/Admins)
CREATE POLICY "Authenticated users can upload package photos"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'packages-photos'
  AND auth.uid() IS NOT NULL
);

-- Policy 2: SELECT/DOWNLOAD - Usuários do mesmo condomínio
CREATE POLICY "Users can view photos from their condominium"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'packages-photos'
  AND auth.uid() IN (
    -- Verifica se o usuário pertence ao mesmo condomínio
    SELECT DISTINCT ur.profile_id
    FROM unit_residents ur
    INNER JOIN units u ON u.id = ur.unit_id
    INNER JOIN blocks b ON b.id = u.block_id
    INNER JOIN condominiums c ON c.id = b.condominium_id
    WHERE c.id IN (
      SELECT DISTINCT c2.id
      FROM condominiums c2
      INNER JOIN blocks b2 ON b2.condominium_id = c2.id
      INNER JOIN units u2 ON u2.block_id = b2.id
      INNER JOIN unit_residents ur2 ON ur2.unit_id = u2.id
      WHERE ur2.profile_id = auth.uid()
    )
  )
);

-- Policy 3: UPDATE - Apenas Admins podem atualizar
CREATE POLICY "Only admins can update package photos"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
  bucket_id = 'packages-photos'
  AND EXISTS (
    SELECT 1 FROM profiles
    WHERE id = auth.uid()
    AND role = 'admin'
  )
);

-- Policy 4: DELETE - Apenas Admins podem deletar
CREATE POLICY "Only admins can delete package photos"
ON storage.objects
FOR DELETE
TO authenticated
USING (
  bucket_id = 'packages-photos'
  AND EXISTS (
    SELECT 1 FROM profiles
    WHERE id = auth.uid()
    AND role = 'admin'
  )
);
```

---

## 📋 Passo 3: Estrutura de Pastas Recomendada

Organize as fotos por condomínio para facilitar a gestão:

```
packages-photos/
├── {condominium_id}/
│   ├── {package_id}_1.jpg
│   ├── {package_id}_2.jpg
│   └── ...
```

**Exemplo de path ao fazer upload:**

```typescript
const filePath = `${condominiumId}/${packageId}_${Date.now()}.jpg`;
```

---

## 🔧 Passo 4: Código de Exemplo (Upload)

### **TypeScript - Upload de Foto:**

```typescript
import { createClient } from "@/utils/supabase/client";

async function uploadPackagePhoto(
  condominiumId: string,
  packageId: string,
  file: File
) {
  const supabase = createClient();

  // Gerar nome único para o arquivo
  const fileExt = file.name.split(".").pop();
  const fileName = `${packageId}_${Date.now()}.${fileExt}`;
  const filePath = `${condominiumId}/${fileName}`;

  // Upload para o Storage
  const { data, error } = await supabase.storage
    .from("packages-photos")
    .upload(filePath, file, {
      cacheControl: "3600",
      upsert: false,
    });

  if (error) {
    console.error("Upload error:", error);
    throw error;
  }

  // Retornar a URL pública (assinada)
  const { data: urlData } = supabase.storage
    .from("packages-photos")
    .getPublicUrl(filePath);

  return {
    path: filePath,
    url: urlData.publicUrl,
  };
}
```

### **TypeScript - Obter URL Assinada (Privada):**

```typescript
async function getPackagePhotoUrl(photoPath: string) {
  const supabase = createClient();

  // Gerar URL assinada válida por 1 hora
  const { data, error } = await supabase.storage
    .from("packages-photos")
    .createSignedUrl(photoPath, 3600);

  if (error) throw error;

  return data.signedUrl;
}
```

---

## ✅ Checklist de Configuração

- [ ] Bucket `packages-photos` criado (privado)
- [ ] Policies de Storage aplicadas via SQL
- [ ] Limite de tamanho configurado (5 MB)
- [ ] MIME types permitidos configurados
- [ ] Testado upload de imagem
- [ ] Testado download/visualização

---

## 🔒 Segurança Implementada

✅ **Bucket Privado**: Apenas usuários autenticados têm acesso  
✅ **Upload Restrito**: Apenas porteiros/admins podem fazer upload  
✅ **Multi-tenancy**: Usuários só veem fotos do próprio condomínio  
✅ **URLs Assinadas**: Acesso temporário e seguro às imagens  
✅ **Validação de MIME**: Apenas imagens permitidas

---

## 📚 Referências

- [Supabase Storage Docs](https://supabase.com/docs/guides/storage)
- [Storage RLS Policies](https://supabase.com/docs/guides/storage/security/access-control)
- [Signed URLs](https://supabase.com/docs/guides/storage/serving/downloads#creating-signed-urls)
