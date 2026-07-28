-- Supprime les doublons en gardant la ligne avec le plus petit id (alphabétique),
-- puis ajoute une contrainte UNIQUE insensible à la casse sur raison_sociale.

-- 1. Supprimer les doublons (garder le premier enregistrement par raison_sociale normalisée)
delete from public.prestataires
where id not in (
  select distinct on (lower(trim(raison_sociale))) id
  from public.prestataires
  order by lower(trim(raison_sociale)), created_at asc nulls last, id asc
);

-- 2. Ajouter un index unique insensible à la casse
create unique index prestataires_raison_sociale_unique
  on public.prestataires (lower(trim(raison_sociale)));
