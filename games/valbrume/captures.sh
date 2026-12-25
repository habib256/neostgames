# Chaque scénario reçoit les mêmes paramètres sur ST et STE. Attendre les
# deux processus avant de lire les captures, même si l'un des deux échoue.
captures_pal() {
  mkdir -p "$work"
  scenario_pal st 250 "$@" >"$work/st.log" 2>&1 &
  pid_st=$!
  scenario_pal ste 750 "$@" >"$work/ste.log" 2>&1 &
  pid_ste=$!
  status=0
  wait "$pid_st" || { cat "$work/st.log" >&2; status=1; }
  wait "$pid_ste" || { cat "$work/ste.log" >&2; status=1; }
  return "$status"
}
