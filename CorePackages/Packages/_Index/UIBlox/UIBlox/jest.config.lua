local parent = script.Parent.Parent

return {
	testMatch = { "**/*.spec" },
	setupFilesAfterEnv = { parent.Utilities.UIBloxInitializer },
}