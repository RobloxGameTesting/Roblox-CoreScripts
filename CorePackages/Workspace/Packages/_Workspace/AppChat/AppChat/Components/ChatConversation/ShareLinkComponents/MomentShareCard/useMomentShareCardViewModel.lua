local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MomentsTypes = require(parent.MomentsTypes)
local RoactUtils = require(parent.RoactUtils)
local UserProfiles = require(parent.UserProfiles)

local MomentShareCardView = require(script.Parent.MomentShareCardView)

local MomentDetailsStatus = require(script.Parent.MomentDetailsStatus)
local buildMomentShareCardMedia = require(script.Parent.buildMomentShareCardMedia)

local getMomentShareCardCornerRadii = require(script.Parent.getMomentShareCardCornerRadii)
local resolveMomentShareCardMetadataText = require(script.Parent.resolveMomentShareCardMetadataText)
local useExperienceName = require(script.Parent.useExperienceName)
local useIsMomentsViewingEligible = require(script.Parent.useIsMomentsViewingEligible)
local useMomentDetails = require(script.Parent.useMomentDetails)
local useMomentShareCardVideoFrame = require(script.Parent.useMomentShareCardVideoFrame)

local Constants = require(AppChat.Constants)
local FFlagAppChatMomentShareCardLoadingSkeletons = require(AppChat.Flags.FFlagAppChatMomentShareCardLoadingSkeletons)
local FFlagAppChatMomentShareCardEdgeCases = require(AppChat.Flags.FFlagAppChatMomentShareCardEdgeCases)
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local useProfileName = require(AppChat.Hooks.useProfileName)
local DataStatus = require(parent.DataHydration).DataStatus

local useScaledValue = Foundation.Hooks.useScaledValue
local useAssetFetchStatus = RoactUtils.Hooks.useAssetFetchStatus
local useTokens = Foundation.Hooks.useTokens

local function useMomentShareCardViewModel(props)
	local momentDetails = useMomentDetails(props.momentId, props.targetIdType)
	local status = momentDetails.status
	local mediaSize = useScaledValue(Constants.GameCard.THUMBNAIL_WIDTH)
	local tokens = useTokens()

	local v = not FFlagAppChatMomentShareCardEdgeCases or useIsMomentsViewingEligible()

	local v2 = FFlagAppChatMomentShareCardEdgeCases and not v

	local creatorId = momentDetails.creatorId
	local userProfilesFetch, profileName
	if FFlagAppChatUseUserProfileHydration then
		profileName = useProfileName(if creatorId then tostring(creatorId) else nil)
	else
		userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = if creatorId then { tostring(creatorId) } else {},
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local username
	if FFlagAppChatUseUserProfileHydration then
		username = profileName.username
	elseif creatorId and userProfilesFetch.data then
		username = UserProfiles.Selectors.getUsernameFromId(
			userProfilesFetch.data,
			creatorId
		)
	end

	local momentShareCardMetadataText = resolveMomentShareCardMetadataText(momentDetails.description, nil, nil)
	local momentShareCardMetadataText2 = resolveMomentShareCardMetadataText(nil, momentDetails.experienceName, nil)
	local experienceName = useExperienceName(
		momentDetails.universeId,
		momentShareCardMetadataText == nil and momentShareCardMetadataText2 == nil
	)

	local momentShareCardMetadataText3 = resolveMomentShareCardMetadataText(
		momentShareCardMetadataText,
		momentShareCardMetadataText2,
		experienceName.name
	)
	local isLoading = status == MomentDetailsStatus.Loading

	local v3
	if FFlagAppChatUseUserProfileHydration then
		v3 = creatorId ~= nil and profileName.status == DataStatus.NotReady
	else
		v3 = creatorId ~= nil and (userProfilesFetch.loading == true or userProfilesFetch.isRetrying == true)
	end

	local isMetadataLoading = FFlagAppChatMomentShareCardLoadingSkeletons
		and momentShareCardMetadataText3 == nil
		and (isLoading or experienceName.isLoading)

	local assetId = momentDetails.assetId
	local captureType = momentDetails.captureType
	local assetAccessContext = momentDetails.assetAccessContext
	local momentShareCardMedia = React.useMemo(
		function()
			if v2 or status ~= MomentDetailsStatus.Ready then
				return nil
			end
			return buildMomentShareCardMedia({
				assetId = assetId,
				captureType = captureType,
				assetAccessContext = assetAccessContext,
			})
		end,
		{
			v2,
			status,
			assetId,
			captureType,
			assetAccessContext,
		}
	)
	local isVideo = momentShareCardMedia ~= nil and momentShareCardMedia.captureType == Enum.CaptureType.Video
	local content
	if momentShareCardMedia ~= nil and momentShareCardMedia.captureType == Enum.CaptureType.Video then
		content = momentShareCardMedia.content
	end
	local momentShareCardVideoFrame = useMomentShareCardVideoFrame(content)
	local posterContent
	if momentShareCardMedia == nil then
		posterContent = nil
	elseif isVideo then
		posterContent = momentShareCardVideoFrame
	else
		posterContent = momentShareCardMedia.posterContent
	end
	local uri = if not isVideo and posterContent ~= nil then posterContent.Uri else nil
	local isSuccess = useAssetFetchStatus(uri) == Enum.AssetFetchStatus.Success
	local isPosterLoaded = if isVideo then momentShareCardVideoFrame ~= nil else isSuccess
	local size_500 = tokens.Size.Size_500

	local momentShareCardCornerRadii = React.useMemo(function()
		return getMomentShareCardCornerRadii(props.isStartOfGroup, props.isIncoming, size_500)
	end, { props.isStartOfGroup, props.isIncoming, size_500 })

	local openMomentsDeepLink = props.openMomentsDeepLink
	local onActivated = React.useCallback(
		function()
			if v2 then
				return
			end
			if openMomentsDeepLink and momentDetails.status == MomentDetailsStatus.Ready then
				openMomentsDeepLink(props.momentId, props.targetIdType)
			end
		end,
		{
			v2,
			openMomentsDeepLink,
			momentDetails.status,
			props.momentId,
			props.targetIdType,
		}
	)

	return {
		status = if v2 then MomentDetailsStatus.Locked else momentDetails.status,
		mediaSize = mediaSize,
		hasMedia = not v2 and (status == MomentDetailsStatus.Loading or momentShareCardMedia ~= nil),
		isVideo = isVideo,
		playIconStyle = tokens.Color.Content.Emphasis,
		posterContent = posterContent,
		isPosterLoaded = isPosterLoaded,
		cornerRadii = momentShareCardCornerRadii,
		username = username,
		metadataText = momentShareCardMetadataText3,
		isUsernameLoading = FFlagAppChatMomentShareCardLoadingSkeletons and username == nil and (isLoading or v3),
		isMetadataLoading = isMetadataLoading,
		onActivated = onActivated,
		selectable = not v2 and status == MomentDetailsStatus.Ready and openMomentsDeepLink ~= nil,
		LayoutOrder = props.LayoutOrder,
	}
end

return useMomentShareCardViewModel