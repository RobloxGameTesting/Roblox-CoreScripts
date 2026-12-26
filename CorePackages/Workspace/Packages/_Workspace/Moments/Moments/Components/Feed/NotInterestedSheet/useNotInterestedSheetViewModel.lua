local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useFeed = require(script.Parent.Parent.FeedContext).useFeed
local SignalActionType = require(Moments.Enums.SignalActionType)
local RecommendationContentType = require(Moments.Analytics.RecommendationContentType)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)

local function useNotInterestedSheetViewModel(data)
	local feed = useFeed()
	local showOtherFeedback, setShowOtherFeedback = React.useState(false)
	local otherText, setOtherText = React.useState("")
	local isLimitReached = SignalsReact.useSignalState(feed.getStatus) == "LimitReached"
	local v = isLimitReached or not feed.isActiveFeed
	local setNotInterestedSheetOpen = feed.setNotInterestedSheetOpen
	local onClose = data.onClose

	React.useEffect(function()
		if v then
			onClose()
			return
		end
		if setNotInterestedSheetOpen ~= nil then
			setNotInterestedSheetOpen(true)
			return function()
				setNotInterestedSheetOpen(false)
			end
		end
		return nil
	end, { v, onClose, setNotInterestedSheetOpen })

	local callback = React.useCallback(function(notInterestedCategory: string, notInterestedComment: string?)
		local recommendationAttribution = makeRecommendationAttribution(
			data.moment.recommendationMetadata,
			nil,
			data.contentType
		)
		if recommendationAttribution == nil then
			return
		end
		local success, result = pcall(function()
			feed.logAction(SignalActionType.NotInterested, recommendationAttribution, {
				notInterestedCategory = notInterestedCategory,
				notInterestedComment = notInterestedComment,
			})
		end)
		if not success then
			warn("Failed to log NotInterested action event", result)
			return
		end
		feed.removeCurrentItem()
	end, { feed, data.moment, data.contentType })

	local onSelectOption = React.useCallback(function(kind: string)
		if kind == "other" then
			setShowOtherFeedback(true)
			return
		end
		callback(kind, nil)
		onClose()
	end, { callback, onClose })

	local onSubmitOther = React.useCallback(function()
		local otherText2 = if otherText ~= "" then otherText else nil
		callback("other", otherText2)
		onClose()
	end, { callback, otherText, onClose })

	if v then
		return nil
	end

	return {
		showOtherFeedback = showOtherFeedback,
		otherText = otherText,
		onClose = onClose,
		onSelectOption = onSelectOption,
		onOtherTextChanged = setOtherText,
		onSubmitOther = onSubmitOther,
	}
end

return useNotInterestedSheetViewModel