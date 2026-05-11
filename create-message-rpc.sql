-- Função RPC para inserir mensagens contornando RLS
-- Execute este script no SQL Editor do Supabase

CREATE OR REPLACE FUNCTION insert_message(
  p_request_id text,
  p_sender_id uuid,
  p_receiver_id uuid,
  p_content text
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  message_id text;
  result json;
BEGIN
  -- Gerar ID único para a mensagem
  message_id := 'msg-' || extract(epoch from now())::text || '-' || substr(md5(random()::text), 1, 9);

  -- Inserir mensagem com SECURITY DEFINER (ignora RLS)
  INSERT INTO messages (
    id,
    request_id,
    sender_id,
    receiver_id,
    content,
    is_read,
    created_at,
    updated_at
  ) VALUES (
    message_id,
    p_request_id,
    p_sender_id,
    p_receiver_id,
    p_content,
    false,
    now(),
    now()
  );

  -- Retornar resultado
  result := json_build_object(
    'id', message_id,
    'request_id', p_request_id,
    'sender_id', p_sender_id,
    'receiver_id', p_receiver_id,
    'content', p_content,
    'is_read', false,
    'created_at', now(),
    'updated_at', now()
  );

  RETURN result;
END;
$$;