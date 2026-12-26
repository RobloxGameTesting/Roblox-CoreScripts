local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local MomentsPostNextToast = require(parent.DataHydration.MomentsPostNextToast)

local GetToastStore = require(Moments.Stores.GetToastStore)
local GetUploadStore = require(Moments.Stores.GetUploadStore)
local getCommentsSheetStore = require(Moments.Components.Comments.Sheet.getCommentsSheetStore)
local getExperienceDetailsSheetStore = require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
local createNextToastCoordinator = require(script.createNextToastCoordinator)

local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)
local FFlagMomentsLinkCopiedOnce = require(Moments.Flags.FFlagMomentsLinkCopiedOnce)
local FFlagMomentsPostFeedbackResultCards = require(parent.SharedFlags).FFlagMomentsPostFeedbackResultCards

local GetPostStatusCardStore =
	if FFlagMomentsPostFeedbackResultCards then require(Moments.Stores.GetPostStatusCardStore) else nil

local getPostInsightsPageStore =
	if FFlagMomentsCreatorAnalytics then require(Moments.Components.PostInsights.getPostInsightsPageStore) else nil

local function createSessionCoordinator()
	local toastStore = GetToastStore(false)
	local uploadStore = GetUploadStore(false)
	local commentsSheetStore = getCommentsSheetStore(false)
	local experienceDetailsSheetStore = getExperienceDetailsSheetStore(false)
	local postInsightsPageStore = if getPostInsightsPageStore ~= nil then getPostInsightsPageStore(false) else nil
	local postStatusCardStore = if GetPostStatusCardStore ~= nil then GetPostStatusCardStore(false) else nil
	local success, result = pcall(function()
		return game:GetService("AppLifecycleObserverService")
	end)
	return createNextToastCoordinator({
		postNextToast = MomentsPostNextToast,
		getHasOtherToast = function(text)
			local hasToasts = #toastStore.getToasts(text) > 0

			local hasPendingReplacement = FFlagMomentsLinkCopiedOnce and toastStore.getHasPendingReplacement(text)
			local hasCards = postStatusCardStore ~= nil and #postStatusCardStore.getCards(text) > 0
			return hasToasts or hasPendingReplacement or hasCards
		end,
		getIsUploading = function(p): boolean
			return uploadStore.getState(p) == "Uploading"
		end,

		getIsCoveringSheetOpen = function(p)
			local isOpen = commentsSheetStore.getIsOpen(p)
			local isOpen2 = experienceDetailsSheetStore.getIsOpen(p)
			local isOpen3 = postInsightsPageStore ~= nil and postInsightsPageStore.getIsOpen(p)
			return isOpen or isOpen2 or isOpen3
		end,
		onAppHidden = if success then result.OnHide else nil,
		onAppShown = if success then result.OnUnhide else nil,
	})
end

return Signals.createComputed(function(_)
	return createSessionCoordinator()
end)