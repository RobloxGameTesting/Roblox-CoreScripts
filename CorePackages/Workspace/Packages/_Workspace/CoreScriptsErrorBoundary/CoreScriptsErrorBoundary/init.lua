local CoreScriptsErrorBoundary = require(script.CoreScriptsErrorBoundary)

return {
	CoreScriptsErrorBoundary = CoreScriptsErrorBoundary,
	Surfaces = require(script.Surfaces),
	ReactTreeCrashedConfig = require(script.ReactTreeCrashedConfig),
	Flags = {
		FFlagCoreScriptsReactTreeCrashCounter = require(script.Flags.FFlagCoreScriptsReactTreeCrashCounter),
	},
	["jest.config"] = script["jest.config"],
}