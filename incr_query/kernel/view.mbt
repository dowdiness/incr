///|

///|
/// An opaque, non-callable recipe View. It exposes no public read operation.
struct View[V] {
  owner : StoreId
  generation : RegionGeneration
  dependency_kind : DependencyKind
  verifier : (QueryContext) -> Verification
  recipe : (QueryContext) -> Result[V, ReadError]
}
