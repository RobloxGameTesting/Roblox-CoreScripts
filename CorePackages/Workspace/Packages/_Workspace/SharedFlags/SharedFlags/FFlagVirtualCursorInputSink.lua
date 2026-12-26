local defineFastFlag = game:DefineFastFlag("VirtualCursorInputSink", false)
local inputSink = game:GetEngineFeature("InputSink")

return defineFastFlag and inputSink