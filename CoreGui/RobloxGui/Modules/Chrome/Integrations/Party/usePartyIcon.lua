local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)

local CrossExperienceVoice = require(CorePackages.Workspace.Packages.CrossExperienceVoice)
local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local getColorFromUserId = require(CorePackages.Workspace.Packages.SquadsCore.getColorFromUserId)
local useLastActiveParticipant = CrossExperienceVoice.Hooks.useLastActiveParticipant
local useSequentialAnimation = CrossExperienceVoice.Hooks.useSequentialAnimation

local usePrevious = RoactUtils.Hooks.usePrevious

local getStandardSizeAvatarHeadShotRbxthumb = require(CorePackages.Workspace.Packages.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local durationInMs = game:DefineFastInt("PartyVoiceTopbarActivityIndicatorAnimationMs", 50)
local defineFastInt = game:DefineFastInt("PartyVoiceTopbarActivityIndicatorDebounceMs", 50)

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice

function createAnimations(value: number, value2: number)
	return {
		ICON_OUT_ANIMATION = {
			value = 0,
			durationInMs = durationInMs,
			easingStyle = Enum.EasingStyle.Linear,
		},
		ICON_IN_ANIMATION = {
			value = value,
			durationInMs = durationInMs,
			easingStyle = Enum.EasingStyle.Linear,
		},
		AVATAR_IN_ANIMATION = {
			value = value2,
			durationInMs = durationInMs,
			easingStyle = Enum.EasingStyle.Linear,
		},
		AVATAR_OUT_ANIMATION = {
			value = 0,
			durationInMs = durationInMs,
			easingStyle = Enum.EasingStyle.Linear,
		},
	}
end

function getDisplayImage(p: number, p2: string)
	return {
		thumbnail = if p ~= -1 then getStandardSizeAvatarHeadShotRbxthumb(tostring(p)) else p2,
		backgroundColor = if p ~= -1 then getColorFromUserId(p) else nil,
	}
end

function usePartyIcon(value: number, value2: number, p: string)
	if GetFFlagEnableCrossExpVoice() then
		local lastActiveParticipant = useLastActiveParticipant()

		local userId = lastActiveParticipant and lastActiveParticipant.userId or -1

		local previous = usePrevious(userId)
		local image, setImage = React.useState(getDisplayImage(userId, p))

		local size, fn = useSequentialAnimation(if userId == -1 then value else value2)

		local animations = React.useMemo(function()
			return createAnimations(value, value2)
		end, { value, value2 })

		local callback = React.useCallback(function(p2: number)
			setImage(function(p3)
				local displayImage = getDisplayImage(p2, p)

				if p3.thumbnail == displayImage.thumbnail and p3.backgroundColor == displayImage.backgroundColor then
					return p3
				end

				return displayImage
			end)
		end, { p, setImage })

		local debounce = React.useMemo(function()
			return CrossExperienceVoice.Utils.debounce(function(p, callback)
				fn(p, callback)
			end, defineFastInt)
		end, {})

		React.useEffect(
			function()
				if previous ~= nil and userId ~= previous then
					debounce.cancel()
					if userId == -1 then
						debounce.call(
							{ animations.AVATAR_OUT_ANIMATION, animations.ICON_IN_ANIMATION },
							function()
								callback(-1)
							end
						)
					elseif previous == -1 then
						fn(
							{ animations.ICON_OUT_ANIMATION, animations.AVATAR_IN_ANIMATION },
							function()
								callback(userId)
							end
						)
					else
						callback(userId)
					end
				else
					callback(userId)
				end
			end,
			{
				userId,
				callback,
				debounce,
				animations,
			}
		)

		return {
			image = image,
			size = size,
		}
	end
	local binding = React.createBinding(value)
	return {
		image = getDisplayImage(-1, p),
		size = binding,
	}
end

return usePartyIcon