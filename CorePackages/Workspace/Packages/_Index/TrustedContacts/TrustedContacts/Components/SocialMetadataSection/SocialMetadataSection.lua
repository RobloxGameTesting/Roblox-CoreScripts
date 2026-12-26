local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)
local UserProfiles = require(parent.UserProfiles)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local GraphQLServer = require(parent.GraphQLServer)

local isCustomNil = require(TrustedContacts.Utils.isCustomNil)

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton

local View = Foundation.View

local UserTile = require(parent.UserTile).UserTile
local LayoutMode = require(parent.UserTile).LayoutMode

local SocialMetadataIconsAndTextsSection = require(script.Parent.SocialMetadataIconsAndTextsSection)
local useSignalProfileInsightsByUserId = require(parent.ProfileInsights).useSignalProfileInsightsByUserId
local AmpUpsell = require(parent.AmpUpsell)
local AmpApiProvider = AmpUpsell.AmpApiProvider
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local FFlagProfilePlatformAddTC = require(parent.SharedFlags).FFlagProfilePlatformAddTC
local FStringParentLinkAmpNameSpace = require(parent.SharedFlags).FStringParentLinkAmpNameSpace
local FFlagTFClassmatesProfileInsight = require(parent.SharedFlags).FFlagTFClassmatesProfileInsight

local userProfileStore = UserProfiles.Stores.UserProfileStore.get()

local function SocialMetadataSection(props)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local v = userProfileStore and userProfileStore.fetchNamesByUserIds({ tostring(props.userId) })(p)
			local v2 = v and v.data and v.data[1]
			local names = v2 and v2.names
			return {
				combinedName = if names then names.getCombinedName(p) else "",
				username = if names then names.getUsername() else "",
			}
		end)
	end, { props.userId })

	local signalState = SignalsReact.useSignalState(computed)
	local username = signalState.username
	local combinedName = signalState.combinedName

	local signalProfileInsightsByUserId, v = useSignalProfileInsightsByUserId({
		userId = props.userId,
		rankingStrategy = "tc_info_boost",
		forceFetch = true,
	})

	local userAgeVerifiedBracket
	if not isCustomNil(signalProfileInsightsByUserId.userAgeVerifiedBracket) then
		userAgeVerifiedBracket = signalProfileInsightsByUserId.userAgeVerifiedBracket
	end

	local _ = {
		under13 = "AccountIdentity.AgeCheck.Label.AgeBandUnder13",
		under17 = "AccountIdentity.AgeCheck.Label.AgeBandOver13",
		under17checked = "AccountIdentity.AgeCheck.Label.AgeBandOver13Checked",
		over18 = "AccountIdentity.AgeCheck.Label.AgeBandOver18",
		over18checked = "AccountIdentity.AgeCheck.Label.AgeBandOver18Checked",
		ageGroupUnder9 = "AccountIdentity.AgeCheck.Label.AgeGroupUnder9",
		ageGroup9To12 = "AccountIdentity.AgeCheck.Label.AgeGroup9To12",
		ageGroup13To15 = "AccountIdentity.AgeCheck.Label.AgeGroup13To15",
		ageGroup16To17 = "AccountIdentity.AgeCheck.Label.AgeGroup16To17",
		ageGroup18To20 = "AccountIdentity.AgeCheck.Label.AgeGroup18To20",
		ageGroupOver21 = "AccountIdentity.AgeCheck.Label.AgeGroupOver21",
		ageGroup18To24 = "AccountIdentity.AgeCheck.Label.AgeGroup18To24",
		ageGroupOver25 = "AccountIdentity.AgeCheck.Label.AgeGroupOver25",
	}

	local localization = useLocalization({
		userAgeVerifiedBracket = userAgeVerifiedBracket,
		yourLinkedParent = "Feature.Friends.Label.YourLinkedParent",
	})

	local state, setState = React.useState(false)

	React.useEffect(function()
		local v = { name = "otherUser", type = "UserId", value = props.userId }
		local list = { v }
		local upsellFeatureAccess = AmpApiProvider.upsellFeatureAccess(
			"IsLinkedChildOf",
			{},
			FStringParentLinkAmpNameSpace,
			list
		)
		setState(upsellFeatureAccess.access == AccessResponseEnum.Granted)
	end, { props.userId })

	local text = React.useMemo(
		function(): string?
			if localization.userAgeVerifiedBracket then
				return ` • {localization.userAgeVerifiedBracket}`
			end
			return nil
		end,
		{ localization.userAgeVerifiedBracket }
	)

	local avatarWithNames = React.useMemo(
		function()
			local tokens = Foundation.Hooks.useTokens()
			return React.createElement(View, {
				tag = "size-0-1200 auto-x row align-y-center",
				LayoutOrder = 1,
			}, {
				UserTile = React.createElement(UserTile, {
					userId = props.userId,
					userPresenceType = Foundation.Enums.UserPresence.None,
					layoutMode = LayoutMode.wide,
					title = if state then localization.yourLinkedParent else combinedName,
					subtitle = if username ~= "" then `@{username}{text or ""}` else nil,
					titleStyle = tokens.Typography.TitleMedium,
					subtitleStyle = tokens.Typography.BodyMedium,
					onActivated = nil,
				}),
			})
		end,
		{
			props.userId,
			combinedName,
			state,
			setState,
			localization.yourLinkedParent,
			username,
			text,
		}
	)

	local profileInsightIconItems = React.useMemo(function()
		return {
			mutualFriends = if not isCustomNil(signalProfileInsightsByUserId.mutualFriends)
				then signalProfileInsightsByUserId.mutualFriends
				else nil,

			friendshipAgeUnixSeconds = if not isCustomNil(signalProfileInsightsByUserId.friendshipAgeUnixSeconds)
				then signalProfileInsightsByUserId.friendshipAgeUnixSeconds
				else nil,

			friendRequestOriginSource = if not isCustomNil(signalProfileInsightsByUserId.friendRequestOriginSource)
				then signalProfileInsightsByUserId.friendRequestOriginSource
				else nil,

			accountCreationDateUnixSeconds = if not isCustomNil(signalProfileInsightsByUserId.accountCreationDateUnixSeconds)
				then signalProfileInsightsByUserId.accountCreationDateUnixSeconds
				else nil,

			localizedCountryName = if not isCustomNil(signalProfileInsightsByUserId.localizedCountryName)
				then signalProfileInsightsByUserId.localizedCountryName
				else nil,

			isClassmate = if FFlagTFClassmatesProfileInsight and signalProfileInsightsByUserId.isClassmate == true
				then true
				else nil,
		}
	end, { signalProfileInsightsByUserId })

	return React.createElement(View, {
		tag = {
			["col size-full-0 auto-y align-x-left radius-medium bg-shift-100"] = true,
			["gap-medium padding-medium"] = props.isVerticallyConstrained,
			["gap-large padding-large"] = not props.isVerticallyConstrained,
		},
		LayoutOrder = 2,
	}, {
		AvatarWithNames = avatarWithNames,
		SocialMetadataIconAndTextList = if v
			then React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, 50),
				LayoutOrder = if FFlagProfilePlatformAddTC then props.layoutOrder else 2,
			})
			else React.createElement(SocialMetadataIconsAndTextsSection, {
				profileInsightIconItems = profileInsightIconItems,
				isVerticallyConstrained = props.isVerticallyConstrained,
				layoutOrder = if FFlagProfilePlatformAddTC then props.layoutOrder else 2,
			}),
	})
end

return SocialMetadataSection