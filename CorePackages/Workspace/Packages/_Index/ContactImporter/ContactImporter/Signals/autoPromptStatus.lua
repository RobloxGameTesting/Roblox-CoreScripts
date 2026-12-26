local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent

local Signal = require(parent.AppCommonLib).Signal

local status
local signal = Signal.new()

local function setStatus(status2: boolean?)
	status = status2
	signal:fire(status2)
end

local function getStatus()
	return status
end

return {
	getStatus = getStatus,
	setStatus = setStatus,
	statusChanged = signal,
}