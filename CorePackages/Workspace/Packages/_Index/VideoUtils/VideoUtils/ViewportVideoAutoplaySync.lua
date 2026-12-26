local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local React = require(parent.React)
local useViewportBounds = require(parent.ViewportUtils).useViewportBounds

local ViewportVideoAutoplayController = require(VideoUtils.ViewportVideoAutoplayController)
local VideoEndReason = require(VideoUtils.Analytics.Enums).VideoEndReason

local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx = require(parent.SharedFlags).FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx

local function ViewportVideoAutoplaySync(p)
	local viewPortBounds = useViewportBounds(p.scrollingFrameRef)

	React.useEffect(
		function()
			local viewportAutoplayController = p.viewportAutoplayController
			if not viewportAutoplayController then
				return
			end

			if not FFlagLuaAppSduiSearchResultsVideoPreview then
				viewportAutoplayController:setWinnerLineOffsetFromTopBarPx(
					FIntLuaAppVideoAutoplayWinnerLineOffsetFromTopBarPx
				)
			end
			viewportAutoplayController:setFeedScopeRef(p.scrollingFrameRef)
			viewportAutoplayController:setViewPortBounds(viewPortBounds)
		end,
		{
			p.viewportAutoplayController,
			p.scrollingFrameRef,
			viewPortBounds,
		}
	)

	React.useEffect(function()
		local viewportAutoplayController = p.viewportAutoplayController
		if not viewportAutoplayController then
			return
		end

		return function()
			viewportAutoplayController:setFeedScopeRef({ current = nil })
			if FFlagLuaAppOneByTwoHoverIdleAutoplay then
				viewportAutoplayController:clearUserIntentCandidate()
			end

			viewportAutoplayController:reset(VideoEndReason.Unmounted)
		end
	end, { p.viewportAutoplayController })

	return nil
end

return ViewportVideoAutoplaySync