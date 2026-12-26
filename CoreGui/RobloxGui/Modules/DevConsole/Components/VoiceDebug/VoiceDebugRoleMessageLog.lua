local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local ShouldShowVoiceDebugRoleViews = require(script.Parent.Parent.ShouldShowVoiceDebugRoleViews)

local Components = script.Parent.Parent.Parent.Components
local InfoBanner = require(Components.InfoBanner)
local VirtualList = require(Components.VirtualList)

local Constants = require(script.Parent.Parent.Parent.Constants)

local CollapsibleSection = require(script.Parent.CollapsibleSection)
local MainViewRemoteOperationsPanel = require(script.Parent.MainViewRemoteOperationsPanel)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugRoleAccess = require(script.Parent.VoiceDebugRoleAccess)
local VoiceDebugRoleLabels = require(script.Parent.VoiceDebugRoleLabels)
local VoiceDebugRoleLogRow = require(script.Parent.VoiceDebugRoleLogRow)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local nameSet = { [VoiceDebugRoleConstants.EventName.VoiceSetupFailed] = true }

local function VoiceDebugRoleMessageLog(props)
	if not ShouldShowVoiceDebugRoleViews() then
		return nil
	end
	local remoteOperations = props.remoteOperations or {}
	local viewerRole = props.viewerRole

	local mergedChronologically = MainViewRemoteOperationsPanel._mergeChronologically(
		remoteOperations.sent or {},
		remoteOperations.received or {}
	)
	local items = {}
	local names = {}
	for i = #mergedChronologically, 1, -1 do
		local item = mergedChronologically[i]
		names[#names + 1] = item.name
		if VoiceDebugRoleAccess.canSeeEvent(viewerRole, item.name) then
			items[#items + 1] = item
		end
	end

	local reconnecting = viewerRole == VoiceDebugViewerRole.Player and VoiceDebugRoleLabels.isReconnecting(names)

	local banner
	if remoteOperations.sent ~= nil and remoteOperations.receivedCaptureEnabled ~= true then
		banner = VoiceDebugRoleConstants.Text.MessageCaptureOffBanner
	elseif reconnecting then
		banner = VoiceDebugRoleConstants.Text.ReconnectingBanner
	end

	local LOG_ROW_HEIGHT = VoiceDebugRoleConstants.LOG_ROW_HEIGHT
	local yOffset
	if #items > 0 then
		yOffset = math.min(#items * LOG_ROW_HEIGHT, VoiceDebugRoleConstants.MAX_MESSAGE_LOG_HEIGHT)
	else
		yOffset = LOG_ROW_HEIGHT * VoiceDebugRoleConstants.EMPTY_LIST_ROW_COUNT
	end

	return Roact.createElement(CollapsibleSection, {
		title = VoiceDebugRoleConstants.Text.MessageLogTitle,
		layoutOrder = props.layoutOrder,
	}, {
		Banner = if banner
			then Roact.createElement(InfoBanner, {
				layoutOrder = 1,
				text = banner,
			})
			else nil,

		List = Roact.createElement(VirtualList, {
			items = items,
			rowHeight = LOG_ROW_HEIGHT,
			renderItem = function(p, layoutOrder)
				return Roact.createElement(VoiceDebugRoleLogRow, {
					text = VoiceDebugRoleLabels.labelForEvent(viewerRole, p.name),
					textColor = if nameSet[p.name] then Constants.Color.ErrorRed else nil,
					layoutOrder = layoutOrder,
				})
			end,
			size = UDim2.new(1, 0, 0, yOffset),
			layoutOrder = 2,
			emptyText = VoiceDebugRoleConstants.Text.NoMessagesYet,
		}),
	})
end

return VoiceDebugRoleMessageLog