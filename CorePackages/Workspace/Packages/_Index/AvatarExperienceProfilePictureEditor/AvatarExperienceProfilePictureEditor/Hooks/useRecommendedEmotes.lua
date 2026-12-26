local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local fetchInternal = require(AvatarExperienceProfilePictureEditor.Api.fetchInternal)
local getEmoteRecommendations = require(AvatarExperienceProfilePictureEditor.Shared.getEmoteRecommendations)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)

local function useRecommendedEmotes()
	local recommendedEmotes, setRecommendedEmotes = React.useState({})
	local isLoading, setIsLoading = React.useState(true)
	local hasError, setHasError = React.useState(false)

	React.useEffect(function()
		local flag = false
		local emoteRecommendationsUrl = getEmoteRecommendations.getEmoteRecommendationsUrl()

		fetchInternal(emoteRecommendationsUrl, Enums.RequestMethods.GET)
			:andThen(function(p)
				if flag then
					return
				end
				setRecommendedEmotes(getEmoteRecommendations.parseEmoteRecommendationsResponse(p.responseBody))
				setIsLoading(false)
			end)
			:catch(function()
				if flag then
					return
				end
				setHasError(true)
				setIsLoading(false)
			end)

		return function()
			flag = true
		end
	end, {})

	return {
		recommendedEmotes = recommendedEmotes,
		isLoading = isLoading,
		hasError = hasError,
	}
end

return useRecommendedEmotes