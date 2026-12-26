local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local Button = Foundation.Button
local Checkbox = Foundation.Checkbox
local Dropdown = Foundation.Dropdown
local Icon = Foundation.Icon
local TextArea = Foundation.TextArea
local Text = Foundation.Text
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local InputVariant = Foundation.Enums.InputVariant
local useTokens = Foundation.Hooks.useTokens

local BuilderIcons = require(parent.BuilderIcons)
local IconVariant = BuilderIcons.IconVariant

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local constants = require(CoreScriptsPlayerFeedback.constants)
local useEscapeDismiss = require(CoreScriptsPlayerFeedback.Hooks.useEscapeDismiss)
local FFlagPlayerSupportPromptEventIngest = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportPromptEventIngest)
local PlayerSupportPromptTelemetry = require(CoreScriptsPlayerFeedback.Telemetry.PlayerSupportPromptTelemetry)
local FFlagEnablePlayerSupportCaptureAttachments = require(CoreScriptsPlayerFeedback.Flags.FFlagEnablePlayerSupportCaptureAttachments)
local FFlagEnablePlayerSupportSuggestionCategory = require(CoreScriptsPlayerFeedback.Flags.FFlagEnablePlayerSupportSuggestionCategory)
local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)
local useCaptureUploads = require(CoreScriptsPlayerFeedback.Hooks.useCaptureUploads)
local useGalleryCaptures = require(CoreScriptsPlayerFeedback.Hooks.useGalleryCaptures)
local CapturePreviewTile = require(CoreScriptsPlayerFeedback.Components.CapturePreviewTile)
local CapturePickerGrid = require(CoreScriptsPlayerFeedback.Components.CapturePickerGrid)
local CapturePickerPreview = require(CoreScriptsPlayerFeedback.Components.CapturePickerPreview)
local getCaptureKey = require(CoreScriptsPlayerFeedback.Utils.getCaptureKey)
local PlayerSupportFields = require(CoreScriptsPlayerFeedback.Components.PlayerSupportFields)
local FFlagPlayerSupportSharedFormFields = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportSharedFormFields)
local FFlagPlayerSupportAlwaysShareUserId = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportAlwaysShareUserId)

local memo = React.memo(function(props)
	local tokens = useTokens()

	local count = 0
	for _ in props.uploadStatuses do
		count += 1
	end
	local flag = count > 0

	local localization = useLocalization({
		CapturesHeading = {
			"CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Heading",
			count = tostring(count),
			max = tostring(props.maxSelections),
		},
		CapturesAdd = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Add",
		CapturesHint = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Hint",
		CapturesEditSelection = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.EditSelection",
		CapturesUploadError = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.UploadError",
	})

	local children = {
		UIGridLayout = React.createElement("UIGridLayout", {
			CellPadding = UDim2.new(0, 6, 0, 6),
			CellSize = UDim2.new(0, 80, 0, 80),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
	}

	local list = {}
	for key, captureStatus in props.uploadStatuses do
		table.insert(list, { key = key, captureStatus = captureStatus })
	end
	table.sort(list, function(a, b)
		return (a.captureStatus.order or 0) < (b.captureStatus.order or 0)
	end)
	local layoutOrder = 0
	for _, item in list do
		layoutOrder += 1
		local key = item.key
		children[item.key] = React.createElement(CapturePreviewTile, {
			capture = item.captureStatus.capture,
			status = item.captureStatus.status,
			failureReason = item.captureStatus.failureReason,
			layoutOrder = layoutOrder,
			onRemove = function()
				props.onCaptureRemoved(key)
			end,
		})
	end

	if flag then
		children.EditSelectionButton = React.createElement("ImageButton", {
			BackgroundColor3 = tokens.Color.Surface.Surface_300.Color3,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Image = "",
			LayoutOrder = layoutOrder + 1,
			Size = UDim2.new(0, 80, 0, 80),
			[React.Event.Activated] = props.onPickerOpen,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			ImageIcon = React.createElement(Icon, {
				name = BuilderIcons.Icon.Image,
				size = IconSize.Medium,
				variant = IconVariant.Filled,
				style = { Color3 = tokens.Color.Content.Muted.Color3 },
				LayoutOrder = 1,
			}),
			Label = React.createElement(Text, {
				Text = localization.CapturesEditSelection,
				tag = "auto-xy text-caption-small text-wrap content-muted",
				LayoutOrder = 2,
			}),
		})
	end

	local flag2 = false
	for _, uploadStatus in props.uploadStatuses do
		if
			uploadStatus.status == "failed"
			and uploadStatus.failureReason ~= Enum.UploadCaptureResult.CaptureModerated
		then
			flag2 = true
		end
	end

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		GroupTransparency = if props.category == "" then 0.75 else 0,
		LayoutOrder = 3,
		padding = { top = UDim.new(0, 4), bottom = UDim.new(0, 4) },
	}, {
		Heading = if flag
			then React.createElement(Text, {
				Text = localization.CapturesHeading,
				tag = "size-0 auto-xy text-title-medium text-wrap text-align-x-left text-align-y-top",
				textStyle = tokens.Color.Content.Emphasis,
				LayoutOrder = 1,
			})
			else nil,

		PreviewGrid = if flag
			then React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
			}, children)
			else nil,

		ErrorHint = if flag2
			then React.createElement(Text, {
				Text = localization.CapturesUploadError,
				tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-left content-alert",
				LayoutOrder = 3,
			})
			else nil,

		EmptyRow = if not flag
			then React.createElement(
				View,
				{ tag = "row align-y-center gap-medium size-full-0 auto-y", LayoutOrder = 2 },
				{
					AddButton = React.createElement(Button, {
						text = localization.CapturesAdd,
						variant = ButtonVariant.Standard,
						size = InputSize.Medium,
						onActivated = props.onPickerOpen,
						isDisabled = props.category == "",
						LayoutOrder = 1,
					}),
					Hint = React.createElement(Text, {
						Text = localization.CapturesHint,
						tag = "fill size-full-0 text-body-medium text-wrap text-align-x-left content-muted",
						LayoutOrder = 2,
					}),
				}
			)
			else nil,
	})
end)

local PLAYER_SUPPORT_CATEGORIES_REQUIRING_USER_ID = constants.PLAYER_SUPPORT_CATEGORIES_REQUIRING_USER_ID

local memo2 = React.memo(function(props)
	local tokens = useTokens()
	local description = props.description
	local setDescription = props.setDescription
	local category = props.category
	local setCategory = props.setCategory
	local shareUserId = props.shareUserId
	local setShareUserId = props.setShareUserId
	local allowCreatorReply = props.allowCreatorReply
	local setAllowCreatorReply = props.setAllowCreatorReply

	local captureUploads, galleryCaptures, state, setState, state2, setState2, state3, setState3
	if FFlagEnablePlayerSupportCaptureAttachments then
		captureUploads = useCaptureUploads()
		galleryCaptures = useGalleryCaptures()
		state, setState = React.useState(false)
		state2, setState2 = React.useState({})
		state3, setState3 = React.useState(nil)
	end

	local MIN_FEEDBACK_LENGTH = constants.MIN_FEEDBACK_LENGTH
	local MAX_PLAYER_SUPPORT_LENGTH = constants.MAX_PLAYER_SUPPORT_LENGTH

	local labels = useLocalization({
		Title = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Title",
		ReportAbuseLead = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ReportAbuse.Lead",
		ReportAbuseLink = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ReportAbuse.Link",
		CategoryLabel = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.Label",
		CategoryPlaceholder = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.Placeholder",
		CategoryItemBugReport = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.BugReport",
		CategoryItemDataRestoreRequest = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.DataRestoreRequest",
		CategoryItemPurchasingIssue = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.PurchasingIssue",
		CategoryItemSuggestion = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.Suggestion",
		CategoryItemOther = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Category.Other",
		DescriptionLabel = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Description.Label",
		DescriptionPlaceholderBugReport = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Placeholder.BugReport",
		DescriptionPlaceholderDataRestoreRequest = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Placeholder.DataRestoreRequest",
		DescriptionPlaceholderPurchasingIssue = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Placeholder.PurchasingIssue",
		DescriptionPlaceholderSuggestion = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Placeholder.Suggestion",
		DescriptionPlaceholderOther = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Placeholder.Other",
		DescriptionHint = {
			"CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Description.CharacterLimitHint",
			MAX = tostring(MAX_PLAYER_SUPPORT_LENGTH),
		},
		ShareUserIdLabel = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ShareUserId.Label",
		ShareUserIdLabelRequired = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ShareUserId.LabelRequired",
		ShareUserIdHint = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.ShareUserId.Hint",
		AllowCreatorReplyLabel = setAllowCreatorReply
			and "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.AllowCreatorReply.Label"
			or nil,
		Send = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Send",
		Add = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Add",
		Cancel = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Cancel",
		Select = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Select",
		Deselect = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Deselect",
		CapturesAdd = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Add",
	})

	local list = {
		{ id = "TICKET_CATEGORY_BUG_REPORT", text = labels.CategoryItemBugReport },
		{ id = "TICKET_CATEGORY_DATA_RESTORE_REQUEST", text = labels.CategoryItemDataRestoreRequest },
		{ id = "TICKET_CATEGORY_PURCHASING_ISSUE", text = labels.CategoryItemPurchasingIssue },
	}

	if FFlagEnablePlayerSupportSuggestionCategory then
		table.insert(list, {
			id = "TICKET_CATEGORY_SUGGESTION",
			text = labels.CategoryItemSuggestion,
		})
	end

	table.insert(list, { id = "TICKET_CATEGORY_OTHER", text = labels.CategoryItemOther })

	local byCategory = {}
	byCategory.TICKET_CATEGORY_BUG_REPORT = labels.DescriptionPlaceholderBugReport
	byCategory.TICKET_CATEGORY_DATA_RESTORE_REQUEST = labels.DescriptionPlaceholderDataRestoreRequest
	byCategory.TICKET_CATEGORY_PURCHASING_ISSUE = labels.DescriptionPlaceholderPurchasingIssue
	byCategory.TICKET_CATEGORY_OTHER = labels.DescriptionPlaceholderOther

	if FFlagEnablePlayerSupportSuggestionCategory then
		byCategory.TICKET_CATEGORY_SUGGESTION = labels.DescriptionPlaceholderSuggestion
	end

	local flag = PLAYER_SUPPORT_CATEGORIES_REQUIRING_USER_ID[category] == true
	local userIdAlwaysShared = FFlagPlayerSupportAlwaysShareUserId and props.userIdAlwaysShared == true
	local v = if userIdAlwaysShared then true else flag or shareUserId

	local repliesDisabled = if setAllowCreatorReply then allowCreatorReply == false else nil

	local len = 0
	local flag2 = false
	local onPickerOpen
	local onToggle
	local onActivated

	if FFlagEnablePlayerSupportCaptureAttachments then
		onPickerOpen = React.useCallback(function()
			if category == "" then
				return
			end
			setState(true)
		end, { category })

		React.useEffect(function()
			if not state then
				setState2({})
				setState3(nil)
				return
			end

			local set = {}
			for k in captureUploads.uploadStatuses do
				set[k] = true
			end
			setState2(set)
			setState3(nil)
			galleryCaptures.load()
		end, { state })

		local captures = React.useMemo(function()
			local captures = {}
			for _, capture in galleryCaptures.captures do
				if state2[getCaptureKey(capture)] then
					table.insert(captures, capture)
				end
			end
			return captures
		end, { galleryCaptures.captures, state2 })

		len = #captures
		flag2 = len >= 5

		onToggle = React.useCallback(function(p)
			local captureKey = getCaptureKey(p)
			setState2(function(byCaptureKey)
				local flag = byCaptureKey[captureKey] == true
				if not flag and flag2 then
					return byCaptureKey
				end
				local clone = table.clone(byCaptureKey)
				if flag then
					clone[captureKey] = nil
				else
					clone[captureKey] = true
				end
				return clone
			end)
		end, { flag2 })

		local hasKey = next(captureUploads.uploadStatuses) ~= nil
		onActivated = function()
			if len == 0 and not hasKey then
				return
			end
			captureUploads.onCapturesAdded(captures)
			setState(false)
		end
	end

	local localization
	if FFlagEnablePlayerSupportCaptureAttachments then
		local captureTime = if state3 then state3.CaptureTime else nil
		local robloxLocaleId = game:GetService("LocalizationService").RobloxLocaleId
		localization = useLocalization({
			dateTime = {
				"CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Picker.DateTime",
				date = if captureTime then captureTime:FormatLocalTime("L", robloxLocaleId) else "",
				time = if captureTime then captureTime:FormatLocalTime("LT", robloxLocaleId) else "",
			},
		})
	end

	local flag3 = MIN_FEEDBACK_LENGTH <= #description
		and MAX_PLAYER_SUPPORT_LENGTH >= #description
		and category ~= ""
		and (not captureUploads or not captureUploads.anyUploading)
		and (not captureUploads or not captureUploads.hasNonModerationFailure)

	if FFlagPlayerSupportPromptEventIngest then
		React.useEffect(function()
			PlayerSupportPromptTelemetry.log({
				action = PlayerSupportPromptTelemetry.Action.Opened,
				category = category,
				shareUserId = v,
				descriptionLength = #description,
			})
		end, {})
	end

	local onActivated2 = React.useCallback(
		function()
			if not flag3 then
				return
			end
			if FFlagPlayerSupportPromptEventIngest then
				PlayerSupportPromptTelemetry.log({
					action = PlayerSupportPromptTelemetry.Action.Submitted,
					category = category,
					shareUserId = v,
					shareUserIdRequired = userIdAlwaysShared or flag,
					repliesDisabled = repliesDisabled,
					descriptionLength = #description,
				})
			end
			pcall(function()
				local SocialService = game:GetService("SocialService")
				if SocialService.SignalFeedbackSubmissionCompleted then
					local state = {
						Description = description,
						Category = category,
						ShareUserIdPreference = v and "SHARE_USER_ID_PREFERENCE_SHARE"
							or "SHARE_USER_ID_PREFERENCE_DO_NOT_SHARE",

						RepliesDisabled = repliesDisabled,
					}
					if FFlagEnablePlayerSupportCaptureAttachments then
						local assetIds = {}
						for _, uploadStatus in captureUploads.uploadStatuses do
							if uploadStatus.status == "succeeded" and uploadStatus.assetId ~= nil then
								table.insert(assetIds, uploadStatus.assetId)
							end
						end
						if #assetIds > 0 then
							state.AssetIds = assetIds
						end
					end
					SocialService:SignalFeedbackSubmissionCompleted("", state)
				end
			end)
			props.closePrompt()
		end,
		if FFlagPlayerSupportPromptEventIngest then {
			description,
			category,
			v,
			flag,
			userIdAlwaysShared,
			repliesDisabled or false,
			flag3,
			captureUploads or false,
			props.closePrompt,
		} else {
			description,
			category,
			v,
			repliesDisabled or false,
			flag3,
			captureUploads or false,
			props.closePrompt,
		}
	)

	local callback = React.useCallback(function()
		pcall(function()
			local SocialService = game:GetService("SocialService")
			if SocialService.SignalFeedbackSubmissionPermissionDenied then
				SocialService:SignalFeedbackSubmissionPermissionDenied()
			end
		end)
		props.onFormAbandoned()
		props.closePrompt()
	end, { props.closePrompt, props.onFormAbandoned })

	local onClose = if FFlagPlayerSupportPromptEventIngest
		then React.useCallback(function()
			PlayerSupportPromptTelemetry.log({
				action = PlayerSupportPromptTelemetry.Action.Dismissed,
				dismissMethod = PlayerSupportPromptTelemetry.DismissMethod.DialogClose,
				category = category,
				shareUserId = v,
				descriptionLength = #description,
			})
			callback()
		end, { callback, category, v, description })
		else callback

	local fn = if FFlagPlayerSupportPromptEventIngest
		then React.useCallback(function()
			PlayerSupportPromptTelemetry.log({
				action = PlayerSupportPromptTelemetry.Action.Dismissed,
				dismissMethod = PlayerSupportPromptTelemetry.DismissMethod.Escape,
				category = category,
				shareUserId = v,
				descriptionLength = #description,
			})
			callback()
		end, { callback, category, v, description })
		else callback

	local onActivated3 = React.useCallback(
		function()
			if FFlagPlayerSupportPromptEventIngest then
				PlayerSupportPromptTelemetry.log({
					action = PlayerSupportPromptTelemetry.Action.ReportAbuseClicked,
					category = category,
					shareUserId = v,
					descriptionLength = #description,
				})
			end
			pcall(function()
				local SocialService = game:GetService("SocialService")
				if SocialService.SignalFeedbackSubmissionPermissionDenied then
					SocialService:SignalFeedbackSubmissionPermissionDenied()
				end
			end)
			props.onFormAbandoned()
			props.closePrompt()
			pcall(function()
				local CoreGui = game:GetService("CoreGui")
				local robloxGui = CoreGui:FindFirstChild("RobloxGui")
				local modules = robloxGui and robloxGui:FindFirstChild("Modules") or nil
				local settings = modules and modules:FindFirstChild("Settings") or nil
				local settingsHub = settings and settings:FindFirstChild("SettingsHub") or nil
				if not settingsHub then
					return
				end
				local module = require(settingsHub)
				module:SetVisibility(true, false, module.Instance.ReportAbusePage)
			end)
		end,
		if FFlagPlayerSupportPromptEventIngest then {
			category,
			v,
			description,
			props.closePrompt,
			props.onFormAbandoned,
		} else { props.closePrompt, props.onFormAbandoned }
	)

	local v2 = if FFlagEnablePlayerSupportCaptureAttachments
		then React.useCallback(function()
			if state3 then
				setState3(nil)
			elseif state then
				setState(false)
			else
				fn()
			end
		end, { state3, state, fn })
		else fn

	useEscapeDismiss("PlayerSupportPromptCancel", v2)

	local captureSection
	if FFlagPlayerSupportSharedFormFields and FFlagEnablePlayerSupportCaptureAttachments then
		captureSection = React.createElement(memo, {
			uploadStatuses = captureUploads.uploadStatuses,
			category = category,
			maxSelections = 5,
			onCaptureRemoved = captureUploads.onCaptureRemoved,
			onPickerOpen = onPickerOpen,
		})
	end

	local createElement = React.createElement
	local root = Dialog.Root
	local props2 = {
		onClose = onClose,
		hasBackdrop = true,
	}
	local title = React.createElement(Dialog.Title, {
		text = if FFlagEnablePlayerSupportCaptureAttachments and state and state3 ~= nil
			then (if state3.CaptureTime ~= nil then localization.dateTime else labels.CapturesAdd)
			elseif FFlagEnablePlayerSupportCaptureAttachments and state then labels.CapturesAdd
			else labels.Title,
	})

	local content = if FFlagEnablePlayerSupportCaptureAttachments and state
		then React.createElement(
			Dialog.Content,
			{ LayoutOrder = 1 },
			{
				PickerBody = if state3 ~= nil
					then React.createElement(CapturePickerPreview, { capture = state3 })
					else React.createElement(CapturePickerGrid, {
						captures = galleryCaptures.captures,
						isLoading = galleryCaptures.isLoading,
						hasMore = galleryCaptures.hasMore,
						selectedKeys = state2,
						maxSelections = 5,
						onToggle = onToggle,
						onPreview = function(p)
							setState3(p)
						end,
						onLoadMore = galleryCaptures.loadMore,
					}),
			}
		)
		else React.createElement(
			Dialog.Content,
			{ LayoutOrder = 1 },
			{
				Body = React.createElement(View, {
					tag = "col gap-medium size-full-0 auto-y",
					padding = { top = UDim.new(0, -(tokens.Gap.XLarge - tokens.Gap.Large)) },
				}, {
					ReportAbuseRow = React.createElement(
						View,
						{ tag = "row gap-small auto-y", LayoutOrder = 0 },
						{
							Lead = React.createElement(Text, {
								Text = labels.ReportAbuseLead,
								tag = "auto-xy",
								LayoutOrder = 1,
							}),
							Link = React.createElement(Text, {
								Text = labels.ReportAbuseLink,
								RichText = true,
								onActivated = onActivated3,
								selection = { Selectable = true },
								tag = "auto-xy",
								LayoutOrder = 2,
							}),
						}
					),

					FormFields = if FFlagPlayerSupportSharedFormFields
						then React.createElement(PlayerSupportFields, {
							categoryOptions = list,
							category = category,
							setCategory = setCategory,
							description = description,
							setDescription = setDescription,
							descriptionPlaceholder = byCategory[category] or "",
							shareUserId = v,
							setShareUserId = setShareUserId,
							forceShareUserId = flag,
							hideShareUserId = userIdAlwaysShared,
							allowCreatorReply = allowCreatorReply,
							setAllowCreatorReply = setAllowCreatorReply,
							labels = labels,
							captureSection = captureSection,
						})
						else nil,

					CategorySection = if FFlagPlayerSupportSharedFormFields
						then nil
						else React.createElement(
							View,
							{ tag = "col gap-small size-full-0 auto-y", LayoutOrder = 1 },
							{
								Label = React.createElement(Text, {
									Text = labels.CategoryLabel,
									tag = "size-0 auto-xy text-title-medium text-wrap text-align-x-left text-align-y-top",
									textStyle = tokens.Color.Content.Emphasis,
									LayoutOrder = 1,
								}),
								DropdownBorder = React.createElement(View, {
									Size = UDim2.new(1, -tokens.Stroke.Standard * 2, 0, 0),
									Position = UDim2.new(0, tokens.Stroke.Standard, 0, 0),
									AutomaticSize = Enum.AutomaticSize.Y,
									tag = "radius-medium",
									stroke = {
										Color = tokens.Color.Stroke.Default.Color3,
										Thickness = tokens.Stroke.Standard,
										Transparency = tokens.Color.Stroke.Default.Transparency,
									},
									cornerRadius = UDim.new(0, tokens.Radius.Medium),
									LayoutOrder = 2,
								}, {
									Dropdown = React.createElement(Dropdown.Root, {
										label = "",
										value = if category ~= "" then category else nil,
										placeholder = labels.CategoryPlaceholder,
										items = list,
										size = InputSize.Medium,
										variant = InputVariant.Utility,
										width = UDim.new(1, 0),
										onItemChanged = function(p)
											setCategory(tostring(p))
										end,
									}),
								}),
							}
						),

					Description = if FFlagPlayerSupportSharedFormFields
						then nil
						else React.createElement(View, {
							tag = "col gap-small size-full-0 auto-y",
							GroupTransparency = if category == "" then 0.75 else 0,
							LayoutOrder = 2,
						}, {
							Label = React.createElement(Text, {
								Text = labels.DescriptionLabel,
								tag = "size-0 auto-xy text-title-medium text-wrap text-align-x-left text-align-y-top",
								textStyle = tokens.Color.Content.Emphasis,
								LayoutOrder = 1,
							}),
							InputBorderSlot = React.createElement(
								View,
								{ tag = "size-full-0 auto-y", LayoutOrder = 2 },
								{
									InputBorder = React.createElement(View, {
										Size = UDim2.new(1, -tokens.Stroke.Standard * 2, 0, 0),
										Position = UDim2.new(0, tokens.Stroke.Standard, 0, 0),
										AutomaticSize = Enum.AutomaticSize.Y,
										tag = "radius-medium",
										stroke = {
											Color = tokens.Color.Stroke.Default.Color3,
											Thickness = tokens.Stroke.Standard,
											Transparency = tokens.Color.Stroke.Default.Transparency,
										},
										cornerRadius = UDim.new(0, tokens.Radius.Medium),
									}, {
										Input = React.createElement(TextArea, {
											text = description,
											onChanged = setDescription,
											placeholder = byCategory[category] or "",
											label = "",
											hint = "",

											width = UDim.new(1, 0),
											variant = InputVariant.Utility,
											numLines = 4,
											size = InputSize.Medium,
											isDisabled = category == "",
										}),
									}),
								}
							),
							Hint = React.createElement(Text, {
								Text = labels.DescriptionHint,
								tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-left text-align-y-top",
								textStyle = tokens.Color.Content.Emphasis,
								LayoutOrder = 3,
							}),
						}),

					CapturesSection = if not FFlagPlayerSupportSharedFormFields and FFlagEnablePlayerSupportCaptureAttachments
						then React.createElement(memo, {
							uploadStatuses = captureUploads.uploadStatuses,
							category = category,
							maxSelections = 5,
							onCaptureRemoved = captureUploads.onCaptureRemoved,
							onPickerOpen = onPickerOpen,
						})
						else nil,

					ShareCheckboxRow = if FFlagPlayerSupportSharedFormFields
						then nil
						else React.createElement(View, {
							tag = "col gap-xsmall size-full-0 auto-y",
							LayoutOrder = if FFlagEnablePlayerSupportCaptureAttachments then 4 else 3,
						}, {
							Checkbox = React.createElement(Checkbox, {
								label = if flag then labels.ShareUserIdLabelRequired else labels.ShareUserIdLabel,
								isChecked = v,
								isDisabled = flag,
								onActivated = function(shareUserId: boolean)
									setShareUserId(shareUserId)
								end,
								size = InputSize.Medium,
								LayoutOrder = 1,
							}),
							HintRow = React.createElement(View, {
								tag = "size-full-0 auto-y",
								padding = { left = UDim.new(0, tokens.Size.Size_600 + tokens.Gap.Medium) },
								LayoutOrder = 2,
							}, {
								Hint = React.createElement(Text, {
									Text = labels.ShareUserIdHint,
									tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-muted",
								}),
							}),
						}),
				}),
			}
		)
	local actions

	if FFlagEnablePlayerSupportCaptureAttachments and state then
		local reactCreateElement = React.createElement
		local dialogActions = Dialog.Actions
		local actions2

		if state3 ~= nil then
			local flag4 = state2[getCaptureKey(state3)] == true
			local v3 = flag4 or not flag2
			actions2 = {
				{
					text = if flag4 then labels.Deselect else labels.Select,
					variant = if flag4 then ButtonVariant.SoftEmphasis
						elseif v3 then ButtonVariant.Emphasis
						else ButtonVariant.Standard,
					isDisabled = not v3 and not flag4,
					onActivated = function()
						onToggle(state3)
						setState3(nil)
					end,
				},
				{
					text = labels.Cancel,
					variant = ButtonVariant.Standard,
					onActivated = function()
						setState3(nil)
					end,
				},
			}
		else
			actions2 = {
				{
					text = labels.Add,
					variant = if len > 0 then ButtonVariant.Emphasis else ButtonVariant.Standard,
					isDisabled = len == 0 and not next(captureUploads.uploadStatuses),
					onActivated = onActivated,
				},
				{
					text = labels.Cancel,
					variant = ButtonVariant.Standard,
					onActivated = function()
						setState(false)
					end,
				},
			}
		end

		local props3 = {
			LayoutOrder = 2,
			actions = actions2,
		}
		actions = reactCreateElement(dialogActions, props3)
	else
		actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 2,
			actions = {
				{
					text = labels.Send,
					variant = if flag3 then ButtonVariant.Emphasis else ButtonVariant.Standard,
					onActivated = onActivated2,
					isDisabled = not flag3,
				},
			},
		})
	end

	local children = {
		Title = title,
		Content = content,
		Actions = actions,
	}
	return createElement(root, props2, children)
end)

return memo2