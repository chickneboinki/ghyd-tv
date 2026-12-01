CREATE TABLE public.viewer_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name text NOT NULL,
  avatar_url text NOT NULL,
  is_kids boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.viewer_profiles TO authenticated;
GRANT ALL ON public.viewer_profiles TO service_role;
ALTER TABLE public.viewer_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own profiles" ON public.viewer_profiles FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE INDEX ON public.viewer_profiles(user_id);

CREATE TABLE public.watch_progress (
  profile_id uuid NOT NULL REFERENCES public.viewer_profiles(id) ON DELETE CASCADE,
  user_id uuid NOT NULL,
  media_type text NOT NULL,
  media_id text NOT NULL,
  title text NOT NULL DEFAULT '',
  poster text,
  backdrop text,
  season int,
  episode int,
  position real NOT NULL DEFAULT 0,
  duration real NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (profile_id, media_type, media_id)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.watch_progress TO authenticated;
GRANT ALL ON public.watch_progress TO service_role;
ALTER TABLE public.watch_progress ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own progress" ON public.watch_progress FOR ALL TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

CREATE TABLE public.watch_parties (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE DEFAULT upper(substr(md5(random()::text), 1, 6)),
  host_id uuid NOT NULL,
  host_name text NOT NULL DEFAULT '',
  name text NOT NULL DEFAULT '',
  media_type text NOT NULL,
  media_id text NOT NULL,
  title text NOT NULL DEFAULT '',
  poster text,
  season integer,
  episode integer,
  audio text NOT NULL DEFAULT 'sub',
  anilist_id integer,
  is_private boolean NOT NULL DEFAULT false,
  playing boolean NOT NULL DEFAULT false,
  position real NOT NULL DEFAULT 0,
  state_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.party_members (
  party_id uuid NOT NULL REFERENCES public.watch_parties(id) ON DELETE CASCADE,
  user_id uuid NOT NULL,
  PRIMARY KEY (party_id, user_id)
);
CREATE TABLE public.party_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  party_id uuid NOT NULL REFERENCES public.watch_parties(id) ON DELETE CASCADE,
  user_id uuid NOT NULL,
  name text NOT NULL DEFAULT '',
  avatar text,
  body text NOT NULL CHECK (char_length(body) BETWEEN 1 AND 500),
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.watch_parties TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.party_members TO authenticated;
GRANT SELECT, INSERT ON public.party_messages TO authenticated;
GRANT ALL ON public.watch_parties, public.party_members, public.party_messages TO service_role;
ALTER TABLE public.watch_parties ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.party_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.party_messages ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.can_see_party(_party uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.watch_parties p WHERE p.id = _party AND (NOT p.is_private OR p.host_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.party_members m WHERE m.party_id = p.id AND m.user_id = auth.uid())))
$$;
CREATE OR REPLACE FUNCTION public.join_party_by_code(_code text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE pid uuid;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'not signed in'; END IF;
  SELECT id INTO pid FROM public.watch_parties WHERE code = upper(trim(_code));
  IF pid IS NULL THEN RETURN NULL; END IF;
  INSERT INTO public.party_members(party_id, user_id) VALUES (pid, auth.uid()) ON CONFLICT DO NOTHING;
  RETURN pid;
END $$;
GRANT EXECUTE ON FUNCTION public.can_see_party(uuid), public.join_party_by_code(text) TO authenticated;

CREATE POLICY "see parties" ON public.watch_parties FOR SELECT TO authenticated USING (
  NOT is_private OR host_id = auth.uid()
  OR EXISTS (SELECT 1 FROM public.party_members m WHERE m.party_id = watch_parties.id AND m.user_id = auth.uid())
);
CREATE POLICY "host creates" ON public.watch_parties FOR INSERT TO authenticated WITH CHECK (host_id = auth.uid());
CREATE POLICY "host updates" ON public.watch_parties FOR UPDATE TO authenticated USING (host_id = auth.uid()) WITH CHECK (host_id = auth.uid());
CREATE POLICY "host deletes" ON public.watch_parties FOR DELETE TO authenticated USING (host_id = auth.uid());
CREATE POLICY "own membership read" ON public.party_members FOR SELECT TO authenticated USING (user_id = auth.uid());
CREATE POLICY "join public" ON public.party_members FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid() AND public.can_see_party(party_id));
CREATE POLICY "leave" ON public.party_members FOR DELETE TO authenticated USING (user_id = auth.uid());
CREATE POLICY "read chat" ON public.party_messages FOR SELECT TO authenticated USING (public.can_see_party(party_id));
CREATE POLICY "send chat" ON public.party_messages FOR INSERT TO authenticated WITH CHECK (user_id = auth.uid() AND public.can_see_party(party_id));

ALTER PUBLICATION supabase_realtime ADD TABLE public.watch_parties;
ALTER PUBLICATION supabase_realtime ADD TABLE public.party_messages;

CREATE TABLE public.saved_parties (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name text NOT NULL DEFAULT '',
  media_type text NOT NULL,
  media_id text NOT NULL,
  title text NOT NULL DEFAULT '',
  poster text,
  season integer,
  episode integer,
  audio text NOT NULL DEFAULT 'sub',
  anilist_id integer,
  is_private boolean NOT NULL DEFAULT false,
  position real NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.saved_parties TO authenticated;
GRANT ALL ON public.saved_parties TO service_role;
ALTER TABLE public.saved_parties ENABLE ROW LEVEL SECURITY;
CREATE POLICY "own saved parties" ON public.saved_parties FOR ALL TO authenticated USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());