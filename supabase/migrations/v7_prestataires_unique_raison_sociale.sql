-- Dédoublonnage des prestataires et contrainte unique sur raison_sociale.
-- Les références (user_evenements, prestataire_contacts, prestations) sont
-- réassignées vers le survivant avant suppression pour respecter les FK/checks.

-- 1. Réassigner user_evenements vers le survivant
WITH survivors AS (
  SELECT DISTINCT ON (lower(trim(raison_sociale)))
    id AS survivor_id,
    lower(trim(raison_sociale)) AS nom_norm
  FROM public.prestataires
  ORDER BY lower(trim(raison_sociale)), created_at ASC NULLS LAST, id ASC
),
duplicates AS (
  SELECT p.id AS dup_id, s.survivor_id
  FROM public.prestataires p
  JOIN survivors s ON lower(trim(p.raison_sociale)) = s.nom_norm
  WHERE p.id != s.survivor_id
)
UPDATE public.user_evenements ue
SET prestataire_id = d.survivor_id
FROM duplicates d
WHERE ue.prestataire_id = d.dup_id;

-- 2. Réassigner prestataire_contacts
WITH survivors AS (
  SELECT DISTINCT ON (lower(trim(raison_sociale)))
    id AS survivor_id,
    lower(trim(raison_sociale)) AS nom_norm
  FROM public.prestataires
  ORDER BY lower(trim(raison_sociale)), created_at ASC NULLS LAST, id ASC
),
duplicates AS (
  SELECT p.id AS dup_id, s.survivor_id
  FROM public.prestataires p
  JOIN survivors s ON lower(trim(p.raison_sociale)) = s.nom_norm
  WHERE p.id != s.survivor_id
)
UPDATE public.prestataire_contacts pc
SET prestataire_id = d.survivor_id
FROM duplicates d
WHERE pc.prestataire_id = d.dup_id;

-- 3. Réassigner prestations
WITH survivors AS (
  SELECT DISTINCT ON (lower(trim(raison_sociale)))
    id AS survivor_id,
    lower(trim(raison_sociale)) AS nom_norm
  FROM public.prestataires
  ORDER BY lower(trim(raison_sociale)), created_at ASC NULLS LAST, id ASC
),
duplicates AS (
  SELECT p.id AS dup_id, s.survivor_id
  FROM public.prestataires p
  JOIN survivors s ON lower(trim(p.raison_sociale)) = s.nom_norm
  WHERE p.id != s.survivor_id
)
UPDATE public.prestations pr
SET prestataire_id = d.survivor_id
FROM duplicates d
WHERE pr.prestataire_id = d.dup_id;

-- 4. Supprimer les doublons
DELETE FROM public.prestataires
WHERE id NOT IN (
  SELECT DISTINCT ON (lower(trim(raison_sociale))) id
  FROM public.prestataires
  ORDER BY lower(trim(raison_sociale)), created_at ASC NULLS LAST, id ASC
);

-- 5. Index unique insensible à la casse
CREATE UNIQUE INDEX prestataires_raison_sociale_unique
  ON public.prestataires (lower(trim(raison_sociale)));
