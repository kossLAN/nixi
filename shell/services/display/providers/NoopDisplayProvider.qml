DisplayProvider {
    name: "No-op"
    providerId: "noop"

    function matches(compositorId: string): bool {
        return true;
    }
}
