local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useAssetFetchStatus = require(parent.RoactUtils).Hooks.useAssetFetchStatus

local AppTelemetryLayer = require(AppChat.Telemetry.Layers.AppTelemetryLayer)
local AssetCardTypes = require(AppChat.Components.ChatConversation.AssetCardView.AssetCardTypes)
local GenericShareLinkTelemetryEvents = require(script.Parent.GenericShareLinkTelemetryEvents)
local GetShareLinkV2Store = require(AppChat.Stores.GetShareLinkV2Store)
local MessageGroupShape = require(AppChat.Components.ChatConversation.Grouping.MessageGroupShape)
local FFlagAppChatGenericShareLinkPreview = require(AppChat.Flags.FFlagAppChatGenericShareLinkPreview)

local ShareLinkClassification = require(AppChat.Components.ChatConversation.Utils.RobloxUrlUtils.ShareLinkClassification)
local ShareLinkV2Enums = require(AppChat.Components.ChatConversation.Utils.RobloxUrlUtils.ShareLinkV2Enums)
local loadFoundationCloudAsset = require(AppChat.Utils.loadFoundationCloudAsset)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local function toAbsoluteUrl(url: string): string -- 1 equivalent call inferred from this helper
	if string.match(url, "^%a[%w+.-]*://") then
		return url
	end
	return `https://{url}`
end

local function openInApp(absoluteUrl: string)
	local LinkingProtocol = require(parent.LinkingProtocol)
	local deepLinkSource = LinkingProtocol.Enums.DeepLinkSource
	local default = LinkingProtocol.LinkingProtocol.default

	if default:isInternalDlicEnabled() then
		local internalDlic = default:createInternalDlic(absoluteUrl, deepLinkSource.LuaInternal)
		if internalDlic ~= nil and internalDlic ~= "" then
			default:detectDeeplinkIntent(internalDlic)
			return
		end
	end
	default:detectURL(absoluteUrl)
end

local function useGenericShareLinkAssetCardViewModel(node)
	local content = React.useMemo(function()
		local foundationCloudAsset = loadFoundationCloudAsset("pictograms/logo")
		return Content.fromUri(foundationCloudAsset)
	end, {})

	local localization = useLocalization({ errorText = "Feature.Chat.Label.ContentLoadingFailed" })

	local isInExperience = useIsInExperience()

	local current = useTelemetry(AppTelemetryLayer.Context)
	local ref = React.useRef(current)
	ref.current = current

	local linkId = node.linkId
	local linkType = node.linkType or ShareLinkV2Enums.LinkType.Unknown
	local status =
		if node.isInvalid then node.status or ShareLinkV2Enums.Status.Invalid else ShareLinkV2Enums.Status.Valid

	React.useEffect(function()
		if GetShareLinkV2Store(false).claimFirstRenderLog(linkId) then
			ref.current.emit(GenericShareLinkTelemetryEvents.Rendered, {
				linkType = linkType,
				status = status,
			})
		end
	end, { linkId, linkType, status })

	local url = node.url
	local absoluteUrl = toAbsoluteUrl(url) -- inferred equivalent call
	local state, setState = React.useState(false)

	React.useEffect(function()
		if isInExperience or node.isInvalid then
			setState(false)
			return nil
		end

		local flag = false
		setState(false)

		local default = require(parent.LinkingProtocol).LinkingProtocol.default
		default:isURLRegistered(absoluteUrl)
			:catch(function()
				return false
			end)
			:andThen(function(flag2: boolean)
				if not flag then
					setState(flag2 == true)
				end
			end)

		return function()
			flag = true
		end
	end, { isInExperience, node.isInvalid, absoluteUrl })

	local onActivated = React.useMemo(function()
		if isInExperience or node.isInvalid or not state then
			return nil
		end
		return function()
			ref.current.emit(GenericShareLinkTelemetryEvents.Tapped, { linkType = linkType })
			openInApp(absoluteUrl)
		end
	end, { isInExperience, node.isInvalid, state, absoluteUrl, linkType })

	local preview = if FFlagAppChatGenericShareLinkPreview then node.preview else nil
	local text =
		if preview and preview.assetId then `rbxthumb://type=Asset&id={preview.assetId}&w={420}&h={420}` else nil

	local isFailure = false
	if FFlagAppChatGenericShareLinkPreview then
		local assetFetchStatus = useAssetFetchStatus(text)
		isFailure = assetFetchStatus == Enum.AssetFetchStatus.Failure
			or assetFetchStatus == Enum.AssetFetchStatus.TimedOut
	end

	local title = if preview then preview.title or preview.description else nil
	local description = if preview and preview.title then preview.description else nil

	return React.useMemo(
		function()
			if node.isInvalid then
				return {
					status = AssetCardTypes.Status.Error,
					groupShape = node.groupShape,
					errorText = localization.errorText,
					media = {
						aspectRatio = 2,
						isSelectable = false,
					},
				}
			end

			local content2 = if text and not isFailure then Content.fromUri(text) else nil

			return {
				status = AssetCardTypes.Status.Ready,
				groupShape = node.groupShape,
				mediaRef = node.mediaRef,
				media = {
					image = content2 or content,

					aspectRatio = if text then 1 else 2,
					isPictogram = content2 == nil,
					pictogramScale = 1,
					imageScale = if content2 then 0.75 else nil,
					onActivated = onActivated,
					isSelectable = onActivated ~= nil,
				},
				footer = {
					titleText = title or url,
					titleMaxLines = 2,
					subtitleText = description,
					onActivated = onActivated,
				},
			}
		end,
		{
			node.isInvalid,
			node.groupShape,
			node.mediaRef,
			content,
			localization.errorText,
			url,
			onActivated,
			text,
			isFailure,
			title,
			description,
		}
	)
end

return useGenericShareLinkAssetCardViewModel