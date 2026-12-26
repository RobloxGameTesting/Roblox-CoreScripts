local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local VideoPlaybackCoordinator = require(parent.VideoUtils).VideoPlaybackCoordinator

local observeGuiOnScreen = require(script.Parent.observeGuiOnScreen)

local function useAvatarMomentFramerateHold(p)
	local result = React.useMemo(function()
		local videoPlaybackCoordinator = VideoPlaybackCoordinator.new()
		local currentShown = false
		local lastCurrent = false
		local fn

		local function refresh() -- 1 equivalent call inferred from this helper
			local current = currentShown and p.current
			if current == lastCurrent then
				return
			end
			lastCurrent = current
			if current then
				videoPlaybackCoordinator:requestPlayback("AvatarMomentScene", false, 0)
			else
				videoPlaybackCoordinator:cancelPlayback("AvatarMomentScene", "AvatarMomentSceneStopped")
			end
		end

		local function setShown(shown: boolean) -- 1 equivalent call inferred from this helper
			currentShown = shown
			refresh() -- inferred equivalent call
		end

		local function untrackPage() -- 1 equivalent call inferred from this helper
			if fn == nil then
				return
			end
			fn()
			fn = nil
			setShown(false) -- inferred equivalent call
		end

		return {
			setShown = setShown,
			trackPage = function(p)
				untrackPage() -- inferred equivalent call
				fn = observeGuiOnScreen(p, setShown)
			end,
			untrackPage = untrackPage,
			refresh = refresh,
		}
	end, { p })

	React.useEffect(function()
		return function()
			result.untrackPage()
			result.setShown(false)
		end
	end, { result })

	return result
end

return useAvatarMomentFramerateHold