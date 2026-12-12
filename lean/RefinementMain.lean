import LexKernel.AuthorityRefinement

def main : IO UInt32 := do
  match LexKernel.AuthorityRefinement.traces with
  | .error e => IO.eprintln e; return 1
  | .ok q => IO.println q.compress; return 0
