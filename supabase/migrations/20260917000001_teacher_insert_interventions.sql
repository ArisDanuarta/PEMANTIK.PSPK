-- Allow teachers and schools to insert and update their own interventions
CREATE POLICY "school_teacher_insert_interventions"
  ON public.interventions FOR INSERT
  WITH CHECK (
    public.jwt_user_role() IN ('school', 'teacher')
    AND school_id = public.jwt_school_id()
  );

CREATE POLICY "school_teacher_update_interventions"
  ON public.interventions FOR UPDATE
  USING (
    public.jwt_user_role() IN ('school', 'teacher')
    AND school_id = public.jwt_school_id()
  )
  WITH CHECK (
    public.jwt_user_role() IN ('school', 'teacher')
    AND school_id = public.jwt_school_id()
  );
