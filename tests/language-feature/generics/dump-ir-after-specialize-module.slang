// Pins the pass name that the IR-dump documentation refers to (see CLAUDE.md's
// "IR Dump" section and extras/split-ir-dump.md): the former `lowerGenerics` pass
// no longer exists — generic and existential lowering is handled by
// `specializeModule` (source/slang/ir-passes/slang-ir-specialize.cpp).
// `-dump-ir-before`/`-dump-ir-after` match the pass name exactly, so a stale name
// silently produces no dump. If this pass is renamed or removed again, this test
// fails and flags the documentation to update.

//TEST:SIMPLE(filecheck=IR):-target spirv-asm -stage compute -entry computeMain -dump-ir-after specializeModule

RWStructuredBuffer<float> outputBuffer;

T square<T : IFloat>(T x) { return x * x; }

[Shader("compute")]
[NumThreads(1, 1, 1)]
void computeMain(uint3 tid : SV_DispatchThreadID)
{
    outputBuffer[tid.x] = square(2.0f);
}

// The dump section for the pass must exist, and the generic call must have been
// resolved to a direct call to the specialized `square(Float)`.
//IR-LABEL: ### AFTER specializeModule:
//IR: func %square
//IR: call %square(
