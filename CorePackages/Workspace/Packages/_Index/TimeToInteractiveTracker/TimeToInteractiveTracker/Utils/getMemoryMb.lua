local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent

local MemoryTracker = require(parent.Memory).MemoryTracker

local function getMemoryMb()
	local memoryTracker = MemoryTracker()
	if not memoryTracker then
		return {}
	end

	local snapshot = memoryTracker.getSnapshot()
	return {
		totalMemoryMB = if snapshot.totalMemory then tonumber(snapshot.totalMemory) else nil,
		luaHeapMB = tonumber(snapshot.luaHeapMb),
	}
end

return getMemoryMb