local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local Cryo = require(parent.Cryo)

local FFlagGlobalTextChatAddPlaySessionField = require(ExpChat.Flags.FFlagGlobalTextChatAddPlaySessionField)
local FFlagExpChatGlobalTabDefault = require(ExpChat.Flags.FFlagExpChatGlobalTabDefault)

local Analytics = ExpChatShared.Analytics

local joined = Cryo.List.join(
	Analytics.DefaultStandardizedFields,
	{ Enum.TelemetryStandardizedField.AddPlaceInstanceId },
	if FFlagGlobalTextChatAddPlaySessionField then { Enum.TelemetryStandardizedField.AddPlaySessionId } else {}
)

local function useTabImpression(data)
	local tabType = data.tabType or "Unknown"
	local badge_count = if data.hasUnreadMessages then 1 else 0

	React.useEffect(
		function()
			if not data.enabled then
				return
			end

			Analytics:TelemetryLogEvent(Analytics.ExpChatTabImpressionConfig, {
				name = data.name,
				type = tabType,
				index = data.index,
				in_overflow = data.inOverflow,
				visible = data.visible,
				badge_count = badge_count,
				is_selected = if FFlagExpChatGlobalTabDefault then data.isSelected == true else nil,
			}, joined)
		end,
		{
			data.enabled,
			data.name,
			tabType,
			data.index,
			data.inOverflow,
			data.visible,
			badge_count,
			if FFlagExpChatGlobalTabDefault then data.isSelected else nil,
		}
	)
end

return useTabImpression