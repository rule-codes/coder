#if Checkpoint
    extension Coder.Choice {

        // TRACKING: rule-codes/toolchain-issues#112. The runtime checks a nested conditional Copyable conformance in time
        // 2^depth, so the builders nest Two as a balanced tree. Once the runtime is fixed, they nest Two directly and
        // Balanced is removed.
        public enum Balanced {}
    }
#endif
