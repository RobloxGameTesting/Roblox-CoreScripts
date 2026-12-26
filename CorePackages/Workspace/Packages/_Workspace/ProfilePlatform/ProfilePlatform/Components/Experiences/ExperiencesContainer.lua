local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Enums = require(ProfilePlatform.Common.Enums)
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue
local NetworkingGames = require(ProfilePlatform.Networking.NetworkingGames)

local Experiences = require(ProfilePlatform.Components.Experiences.Experiences)
local ExperiencesSkeleton = require(ProfilePlatform.Components.Experiences.ExperiencesSkeleton)
local GameVotesRodux = require(parent.GameVotesRodux)
local FetchGameVotes = GameVotesRodux.GameVotes.FetchGameVotes
local myRoduxNetworkingImpl = require(ProfilePlatform.Networking.myRoduxNetworkingImpl)

local FFlagEnableCommunityProfileLoadingSkeletons = require(ProfilePlatform.Flags.FFlagEnableCommunityProfileLoadingSkeletons)

local v = {}

local function ExperiencesContainer(props)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.Experiences)
	local state, setState = React.useState(if FFlagEnableCommunityProfileLoadingSkeletons then true else false)

	local experiences = profileJsonComponent.experiences or v

	local keys = React.useMemo(function()
		return Cryo.List.map(experiences, function(experience, _)
			return tostring(experience.universeId)
		end)
	end, { experiences })

	local dispatch = useDispatch()

	React.useEffect(function()
		if not Cryo.isEmpty(keys) then
			dispatch(NetworkingGames.GetExperiencesDetails.API(keys))
				:catch(function(_) end)
				:finally(function()
					if FFlagEnableCommunityProfileLoadingSkeletons then
						setState(false)
					end
				end)
			for _, key in keys do
				dispatch(FetchGameVotes.Fetch(myRoduxNetworkingImpl, key)):catch(function(_) end)
			end
		elseif FFlagEnableCommunityProfileLoadingSkeletons then
			setState(false)
		end
	end, { keys })
	local result = useSelector(function(p)
		return getDeepValue(p, "ProfilePlatform.Games.byGameId") or v
	end)

	local experienceDetails = React.useMemo(function()
		local result2 = {}
		for _, key in keys do
			if result[key] then
				table.insert(result2, result[key])
			end
		end
		return result2
	end, { keys, result })

	if FFlagEnableCommunityProfileLoadingSkeletons and state then
		return React.createElement(ExperiencesSkeleton, {
			layoutOrder = props.layoutOrder,
			numSkeletons = #experiences,
		})
	end

	if #experienceDetails == 0 then
		return nil
	end

	return React.createElement(Experiences, {
		layoutOrder = props.layoutOrder,
		experienceDetails = experienceDetails,
	})
end

return ExperiencesContainer