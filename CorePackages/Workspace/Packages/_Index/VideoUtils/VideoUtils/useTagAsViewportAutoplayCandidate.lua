local CollectionService = game:GetService("CollectionService")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)

local FeedVideoPlaybackContext = require(script.Parent.FeedVideoPlaybackContext)
local ViewportAutoplayVideoKeyAttribute = require(script.Parent.ViewportAutoplayVideoKeyAttribute)
local UserIntentModeAutoplayCandidateTag = require(script.Parent.UserIntentModeAutoplayCandidateTag)
local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason
local ViewportAutoplayCandidateTag = require(script.Parent.ViewportAutoplayCandidateTag)
local ViewportAutoplayRowSpanAttribute = require(script.Parent.ViewportAutoplayRowSpanAttribute)
local ViewportAutoplayCellVerticalPaddingAttribute = require(script.Parent.ViewportAutoplayCellVerticalPaddingAttribute)
local ViewportAutoplayAlignmentTypeAttribute = require(script.Parent.ViewportAutoplayAlignmentTypeAttribute)
local alignmentType = require(parent.DiscoveryTypes).GameCollectionItemTypes.AlignmentType

local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppTileVideoCandidateOnly = require(parent.SharedFlags).FFlagLuaAppTileVideoCandidateOnly
local FFlagLuaAppFixHiddenTileVideoCleanup = require(parent.SharedFlags).FFlagLuaAppFixHiddenTileVideoCleanup
local FFlagLuaAppVideoAutoplayFeedElection = require(parent.SharedFlags).FFlagLuaAppVideoAutoplayFeedElection
local FFlagLuaAppVideoAutoplayElectOnNewCandidate = require(script.Parent.FFlagLuaAppVideoAutoplayElectOnNewCandidate)

local function isVideoAutoplayCandidate(flag: boolean?): boolean -- 2 equivalent calls inferred from this helper
	return not FFlagLuaAppTileVideoCandidateOnly or flag == true
end

local function shouldTagUserIntentModeCandidate(
	flag: boolean?,
	flag2: boolean?,
	isUserIntentModeAutoplayCandidate: boolean
) -- 1 equivalent call inferred from this helper
	return not (FFlagLuaAppFixHiddenTileVideoCleanup and flag2)
		and (isVideoAutoplayCandidate(flag) or isUserIntentModeAutoplayCandidate) -- inferred equivalent call
end

local function shouldNotifyUserIntentModeCandidateRegistered(
	userIntentWithSelectiveAutoplay: boolean,
	electOnNewCandidate: boolean
) -- 1 equivalent call inferred from this helper
	return userIntentWithSelectiveAutoplay
		or FFlagLuaAppVideoAutoplayFeedElection and (electOnNewCandidate or FFlagLuaAppVideoAutoplayElectOnNewCandidate)
end

local function useTagAsViewportAutoplayCandidate(
	p,
	p2,
	flag: boolean?,
	flag2: boolean?,
	p3: number?,
	p4: number?,
	p5: string?,
	p6
)
	local viewportVideoAutoplayController = if p2 then p2.viewportVideoAutoplayController else nil

	local videoKey = if FFlagLuaAppOneByTwoHoverIdleAutoplay and p6 then p6.videoKey else nil

	local isUserIntentModeAutoplayCandidate = FFlagLuaAppOneByTwoHoverIdleAutoplay
		and p6 ~= nil
		and p6.isUserIntentModeAutoplayCandidate
	local v = FFlagLuaAppOneByTwoHoverIdleAutoplay and p6 ~= nil

	React.useEffect(
		function()
			if not viewportVideoAutoplayController then
				return
			end

			if FFlagLuaAppOneByTwoHoverIdleAutoplay then
				if not shouldTagUserIntentModeCandidate(flag, flag2, isUserIntentModeAutoplayCandidate) then -- inferred equivalent call
					return
				end
			else
				if FFlagLuaAppTileVideoCandidateOnly and not flag then
					return
				end

				if FFlagLuaAppFixHiddenTileVideoCleanup and flag2 then
					return
				end
			end

			local current = p.current
			if not current then
				return
			end

			if p3 == 2 and p5 ~= alignmentType.LeftPin and p5 ~= alignmentType.RightPin then
				return
			end

			if FFlagLuaAppOneByTwoHoverIdleAutoplay and videoKey then
				current:SetAttribute(ViewportAutoplayVideoKeyAttribute, videoKey)
			end

			if p3 ~= nil then
				current:SetAttribute(ViewportAutoplayRowSpanAttribute, p3)
				current:SetAttribute(ViewportAutoplayCellVerticalPaddingAttribute, p4)
				current:SetAttribute(ViewportAutoplayAlignmentTypeAttribute, p5)
			end

			if not FFlagLuaAppOneByTwoHoverIdleAutoplay or isVideoAutoplayCandidate(flag) then -- inferred equivalent call
				CollectionService:AddTag(current, ViewportAutoplayCandidateTag)
			end
			if FFlagLuaAppOneByTwoHoverIdleAutoplay and isUserIntentModeAutoplayCandidate then
				CollectionService:AddTag(current, UserIntentModeAutoplayCandidateTag)
			end

			if FFlagLuaAppOneByTwoHoverIdleAutoplay then
				if shouldNotifyUserIntentModeCandidateRegistered( -- inferred equivalent call
					v and viewportVideoAutoplayController:isUserIntentWithSelectiveAutoplay(),
					viewportVideoAutoplayController.electOnNewCandidate
				) then
					viewportVideoAutoplayController:onCandidateRegistered(current)
				end
			elseif
				FFlagLuaAppVideoAutoplayFeedElection
				and (
					viewportVideoAutoplayController.electOnNewCandidate
					or FFlagLuaAppVideoAutoplayElectOnNewCandidate
				)
			then
				viewportVideoAutoplayController:onCandidateRegistered(current)
			end

			return function()
				CollectionService:RemoveTag(current, ViewportAutoplayCandidateTag)
				if FFlagLuaAppOneByTwoHoverIdleAutoplay then
					CollectionService:RemoveTag(current, UserIntentModeAutoplayCandidateTag)
				end

				if p3 ~= nil then
					current:SetAttribute(ViewportAutoplayRowSpanAttribute, nil)
					current:SetAttribute(ViewportAutoplayCellVerticalPaddingAttribute, nil)
					current:SetAttribute(ViewportAutoplayAlignmentTypeAttribute, nil)
				end

				if FFlagLuaAppOneByTwoHoverIdleAutoplay then
					current:SetAttribute(ViewportAutoplayVideoKeyAttribute, nil)
				end

				viewportVideoAutoplayController:resetIfActiveInstance(current, VideoEndReason.Unmounted)
			end
		end,
		{
			viewportVideoAutoplayController,
			p,
			if FFlagLuaAppTileVideoCandidateOnly then flag else nil,
			if FFlagLuaAppFixHiddenTileVideoCleanup then flag2 else nil,
			p3,
			p4,
			p5,
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then videoKey else nil,
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then isUserIntentModeAutoplayCandidate else nil,
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then v else nil,
		}
	)
end

return useTagAsViewportAutoplayCandidate