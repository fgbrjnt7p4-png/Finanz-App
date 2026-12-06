# Release handoff
Do not publish yet. Web source updated on main; native prototypes and release checks on release-4.0. No native build or verified CI result yet.

1. Establish macOS/Xcode build environment, install pinned dependencies and commit lockfile, generate native project. Register and compile native plugins, wire UI, lifecycle and entitlement checks; run simulator/device tests. No production data until migration tested.
2. Obtain original approved logo PNG and integrate web icon and native asset catalog; confirm brand clearance.
3. Set up isolated Supabase staging, apply deletion migrations, deploy function disabled, verify rate limit and cascade and test with disposable accounts before enabling destructive operation. Never use real financial data for destructive tests.
4. Verify operator details, privacy disclosures, terms and support URLs. Legal review.
5. Apple developer enrollment/signing, App Store Connect product, sandbox and TestFlight only after build gates pass.
6. Execute release test plan, resolve failures, then request explicit publication approval.
