local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local IconName = Foundation.Enums.IconName

local BuildOverflowMenuButton = require(script.Parent.BuildOverflowMenuButton)
local StopPlaytestButton = require(script.Parent.StopPlaytestButton)
local GetBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore)
local createBuildOverflowMenuStore = require(BuildExperience.Stores.GetBuildOverflowMenuStore.createBuildOverflowMenuStore)
local PublishStatus = require(BuildExperience.Chat.PublishStatus)
local leaveExperience = require(BuildExperience.utils.leaveExperience)
local FFlagBuildExperienceMenuImprovements = require(BuildExperience.Flags.FFlagBuildExperienceMenuImprovements)

local FFlagBuildExperienceInExperienceEntryTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceInExperienceEntryTelemetry)
local getInExperienceEventIds = require(BuildExperience.Telemetry.getInExperienceEventIds)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function BuildPillMenu(props)
	local store = props.store or GetBuildOverflowMenuStore()
	local publishStatus = PublishStatus.usePublishStatus(props.target)

	local onAction = React.useCallback(
		function(p)
			if p.type == "openPage" then
				if props.onOpenPage then
					props.onOpenPage(p.page)
				end
			elseif p.type == "openInvitePicker" then
				if props.onOpenInvitePicker then
					props.onOpenInvitePicker()
				end
			elseif p.type == "openInviteManagement" then
				if props.onOpenPlaytestManagement then
					props.onOpenPlaytestManagement()
				end
			elseif props.onAction then
				props.onAction(p)
			end
		end,
		{
			props.onAction,
			props.onOpenPage,
			props.onOpenInvitePicker,
			props.onOpenPlaytestManagement,
		}
	)

	return React.createElement(React.Fragment, nil, {
		Pill = React.createElement(View, {
			Position = props.position,
			AnchorPoint = props.anchorPoint,
			LayoutOrder = props.layoutOrder,
			tag = "row align-y-center gap-xsmall size-0-1100 auto-x padding-x-xsmall radius-circle clip bg-over-media-0",
			testId = props.testId,
		}, {
			StopPlaytest = if FFlagBuildExperienceMenuImprovements
				then React.createElement(StopPlaytestButton, {
					layoutOrder = 0,

					onActivated = function()
						if FFlagBuildExperienceInExperienceEntryTelemetry then
							sendBuildExperienceEvent("PLAYTEST_STOP_CLICK", {
								universeId = props.target.universeId,
								placeId = props.target.placeId,
								conversationId = props.target.sessionId or getInExperienceEventIds().conversationId,
							}, { context = "in_experience_pill" })
						end

						leaveExperience()
					end,
				})
				else nil,

			Overflow = React.createElement(BuildOverflowMenuButton, {
				layoutOrder = 3,
				icon = IconName.ThreeDotsHorizontal,
				store = store,
				target = props.target,
				hasPublishedTurn = publishStatus.hasPublishedTurn,
				hasPublishedVersion = publishStatus.hasPublishedVersion,
				onAction = onAction,
				onOpenCreatorCreditPage = props.onOpenCreatorCreditPage,
			}),
		}),
	})
end

return BuildPillMenu