import WebGPU

/// A bind group that's only rebuilt when the identity of its resources changes.
@MainActor
struct CachedBindGroup {
    /// The layout bind groups are created with.
    let layout: BindGroupLayout

    /// The current bind group, and the entries it was created from, which retain their resources so identities stay
    /// unique.
    private var current: (bindGroup: BindGroup, entries: [BindGroupEntry])?

    /// Creates a cache for bind groups with `layout`.
    init(layout: BindGroupLayout) {
        self.layout = layout
    }

    /// Returns a bind group for `entries`, reusing the current one if its resources are the same objects.
    mutating func bindGroup(for entries: [BindGroupEntry]) -> BindGroup {
        if let current, current.entries.elementsEqual(entries, by: ==) {
            return current.bindGroup
        }
        let bindGroup = GraphicsDevice.default.device.createBindGroup(descriptor: BindGroupDescriptor(
            layout: layout,
            entries: entries))
        current = (bindGroup, entries)
        return bindGroup
    }
}

private extension BindGroupEntry {
    /// Whether two entries bind the same resource objects, with the same range, to the same binding.
    static func == (lhs: BindGroupEntry, rhs: BindGroupEntry) -> Bool {
        lhs.binding == rhs.binding
            && lhs.buffer === rhs.buffer
            && lhs.offset == rhs.offset
            && lhs.size == rhs.size
            && lhs.sampler === rhs.sampler
            && lhs.textureView === rhs.textureView
    }
}
