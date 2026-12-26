local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)

local getLocalUserId = require(Moments.Utils.getLocalUserId)
local GetPostStatusCardStore = require(Moments.Stores.GetPostStatusCardStore)
local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)
local sendrPostStatusToast = require(script.Parent.sendrPostStatusToast)

local FFlagMomentsPostFeedback = SharedFlags.FFlagMomentsPostFeedback

local v = if FFlagMomentsPostFeedback then require(parent.Loggers).Logger:new("Moments.Upload") else nil

local function shouldHidePostStatusToast()
	local postStatusCardStore = GetPostStatusCardStore(false)
	local flag = false
	local flag2 = false

	local idSet = {}
	local function noteLiveCardPost(id: string) -- 2 equivalent calls inferred from this helper
		flag = true
		if postStatusCardStore.hadToastHidden(id) then
			return
		end
		if postStatusCardStore.hadToastProbablySpent(id) then
			flag2 = true
		else
			idSet[id] = true
		end
	end
	for _, card in postStatusCardStore.getCards(false) do
		if card.cardType == "Live" then
			noteLiveCardPost(card.id) -- inferred equivalent call
		end
	end
	local localUserId = getLocalUserId()
	local pendingUserMoment
	if localUserId ~= nil then
		pendingUserMoment = MomentsGetMomentsUserStore(false).getPendingUserMoments(false)[localUserId]
	end

	local momentIds = {}
	if pendingUserMoment ~= nil then
		for _, v in pendingUserMoment do
			local momentId = v.moment.momentId
			if postStatusCardStore.hasHadLiveCard(momentId) then
				noteLiveCardPost(momentId) -- inferred equivalent call
			elseif
				v.status ~= "Moderated"
				and not postStatusCardStore.hadToastHidden(momentId)
				and not postStatusCardStore.isUploading(momentId)
			then
				if postStatusCardStore.hadToastProbablySpent(momentId) then
					flag2 = true
				elseif v.publishedMoment == nil and postStatusCardStore.isAwaitingLiveCard(momentId) then
					table.insert(momentIds, momentId)
				else
					return false, nil, false
				end
			end
		end
	end

	local foundKey
	local count = 0
	for k in idSet do
		foundKey = k
		count += 1
	end
	if #momentIds > 0 then
		if count > 0 then
			return false, nil, false
		end
		if #momentIds == 1 then
			return true, momentIds[1], flag2
		end

		return true, momentIds[#momentIds], true
	end
	if not flag then
		return false, nil, false
	end
	if count == 1 then
		return true, foundKey, true
	end
	return true, nil, false
end

local function useHidePostStatusToast()
	local momentsTabIsVisible = useMomentsTabIsVisible()
	React.useEffect(function()
		if not momentsTabIsVisible then
			return nil
		end
		return sendrPostStatusToast.listen(function(data)
			if sendrPostStatusToast.isFailure(data) then
				if v ~= nil then
					v:debug("event=post_status_toast decision=shown reason=failure")
				end
				return
			end
			local success, v2, v3 = shouldHidePostStatusToast()
			if v ~= nil then
				v:debug(
					"event=post_status_toast decision={} creditedMomentId={} guess={}",
					success and "hidden" or "shown",
					v2 or "nil",
					tostring(v3)
				)
			end
			if success then
				sendrPostStatusToast.dismiss(data)
				if v2 ~= nil then
					if v3 then
						GetPostStatusCardStore(false).markToastProbablySpentFor(v2)
					else
						GetPostStatusCardStore(false).markToastHiddenFor(v2)
					end
				end
			end
		end)
	end, { momentsTabIsVisible })
end

return useHidePostStatusToast