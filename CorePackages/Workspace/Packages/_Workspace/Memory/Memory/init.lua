local MemoryTracker = require(script.Common.MemoryTracker)
local MemoryScope = require(script.Common.MemoryScope)
local MemoryShell = require(script.Profiling.MemoryShell)
local FFlagEnableMemoryShell = require(script.Flags.FFlagEnableMemoryShell)

local function start(flag: boolean?, value: string?, p)
	if flag then
		local memoryTracker = MemoryTracker(value, p)
		if memoryTracker then
			memoryTracker:start()
		end
	end

	if FFlagEnableMemoryShell then
		MemoryShell.start(value or "app")
	end
end

return {
	["jest.config"] = script["jest.config"],
	MemoryTracker = MemoryTracker,
	MemoryScope = MemoryScope,
	start = start,
}