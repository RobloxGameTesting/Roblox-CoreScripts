local function isRunningInStudio(): boolean
	return game:GetService("RunService"):IsStudio() and not _G.__TESTEZ_RUNNING_TEST__
end

return isRunningInStudio