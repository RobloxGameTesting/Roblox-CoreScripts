local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local adUpsellVisibilityUtils = require(script.Parent.adUpsellVisibilityUtils)
local AdUpsellMilestoneView = require(script.Parent.AdUpsellMilestoneView)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local FFlagBuildAdUpsellPinned = require(BuildExperience.Flags.FFlagBuildAdUpsellPinned)

local function useAdUpsellMilestoneViewModel(data)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	React.useEffect(
		function()
			if data.isImpressed then
				ref2.current = data.anchorId
				return
			end
			if ref2.current == data.anchorId then
				return
			end

			local current = ref.current
			if FFlagBuildAdUpsellPinned then
				if current == nil or not data.isPageVisible then
					return
				end
				ref2.current = data.anchorId
				data.onImpression(data.anchorId)
				return
			end
			local scrollingFrameRefCurrent = data.scrollingFrameRef and data.scrollingFrameRef.current
			if scrollingFrameRefCurrent == nil or current == nil then
				return
			end
			local connections = {}
			local done = false
			local function disconnectListeners() -- 1 equivalent call inferred from this helper
				if done then
					return
				end
				done = true
				for _, connection in connections do
					connection:Disconnect()
				end
				table.clear(connections)
			end
			local function reportIfVisible()
				if
					ref2.current ~= data.anchorId
					and data.isPageVisible
					and current:IsDescendantOf(scrollingFrameRefCurrent)
					and adUpsellVisibilityUtils.isCardVisibleInScrollViewport(scrollingFrameRefCurrent, current)
				then
					ref2.current = data.anchorId
					data.onImpression(data.anchorId)
					disconnectListeners() -- inferred equivalent call
				end
			end
			connections = {
				scrollingFrameRefCurrent:GetPropertyChangedSignal("CanvasPosition"):Connect(reportIfVisible),
				scrollingFrameRefCurrent:GetPropertyChangedSignal("AbsolutePosition"):Connect(reportIfVisible),
				scrollingFrameRefCurrent:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(reportIfVisible),
				current:GetPropertyChangedSignal("AbsolutePosition"):Connect(reportIfVisible),
				current:GetPropertyChangedSignal("AbsoluteSize"):Connect(reportIfVisible),
			}
			reportIfVisible()
			return disconnectListeners
		end,
		{
			data.anchorId,
			data.isImpressed,
			data.isPageVisible,
			data.onImpression,
			data.scrollingFrameRef,
		}
	)

	return {
		order = data.order,
		congratsText = data.congratsText,
		freePromotionsRemaining = if FFlagBuildAgentAdCampaignCard then data.freePromotionsRemaining else nil,
		cardRef = ref,
		isCreatePending = data.isCreatePending,
		isCreateDisabled = data.isCreateDisabled,
		onCreate = data.onCreate,
		onDismiss = data.onDismiss,
	}
end

return useAdUpsellMilestoneViewModel