import LexKernel.Ports.Evaluation
import LexKernel.Semantics.Catalog

/-! Project only the linked vocabulary into the request decoder. -/
namespace LexKernel

def Catalog.recordSchema {laws} (catalog : Catalog laws) : Ports.RecordSchema :=
  ⟨catalog.observations, catalog.inquiries, laws.flatMap (·.stipulable)⟩

end LexKernel
