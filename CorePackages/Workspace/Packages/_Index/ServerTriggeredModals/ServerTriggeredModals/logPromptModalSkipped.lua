local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local SharedFlags = require(parent.SharedFlags)
local sendPromptModalSkippedEvent = require(ServerTriggeredModals.sendPromptModalSkippedEvent)
local PromptEntry = require(ServerTriggeredModals.SduiV2.Types.PromptEntry)

local FFlagPromptsImpressionUsesTitle = SharedFlags.FFlagPromptsImpressionUsesTitle

local reason = {
	AlreadyShown = "alreadyShown",
	NotFocused = "notFocused",
	IncompleteEntry = "incompleteEntry",
	LegacyMetadata = "legacyMetadata",
}

local dict = {}
local set = {}

local function getModalType(p) -- 2 equivalent calls inferred from this helper
	return (if FFlagPromptsImpressionUsesTitle then p.title else p.robloxComponentType) or ""
end

local function markShown(key: string, p)
	if dict[key] == nil then
		dict[key] = p
	end
end

local function log(reason2: string, entryPoint: string, item)
	local identifier = item.identifier or ""
	local modalType = getModalType(item) -- inferred equivalent call
	local entry = dict[entryPoint]

	if
		reason2 == reason.AlreadyShown
		and entry ~= nil
		and item.identifier ~= nil
		and entry.identifier == item.identifier
	then
		return
	end
	local text = entryPoint .. "|" .. identifier .. "|" .. modalType .. "|" .. reason2
	if set[text] then
		return
	end
	set[text] = true

	sendPromptModalSkippedEvent({
		reason = reason2,
		modalId = identifier,
		modalType = modalType,
		entryPoint = entryPoint,
		shownByModalId = entry and entry.identifier or "",
		shownByModalType = if entry then getModalType(entry) else "", -- inferred equivalent call
	})
end

local function logAll(reason: string, entryPoint: string, items)
	for _, item in items do
		log(reason, entryPoint, item)
	end
end

local function resetForTests()
	dict = {}
	set = {}
end

return {
	Reason = reason,
	log = log,
	logAll = logAll,
	markShown = markShown,
	resetForTests = resetForTests,
}