local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local FFlagMomentsCommentRowRedesign = require(Moments.Flags.FFlagMomentsCommentRowRedesign)
local FFlagMomentsCommentRowTrailingReaction = require(Moments.Flags.FFlagMomentsCommentRowTrailingReaction)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)
local FFlagMomentsEngagementToasts = require(Moments.Flags.FFlagMomentsEngagementToasts)
local ImageWithSkeleton = require(Moments.Components.ImageWithSkeleton)
local CommentActionsMenu = require(script.Parent.CommentActionsMenu)
local CommentDeleteConfirmationDialog = require(script.Parent.CommentDeleteConfirmationDialog)
local CommentReactionButton = require(script.Parent.CommentReactionButton)
local CommentRowHighlight = require(script.Parent.CommentRowHighlight)
local CommentTranslationToggle = require(script.Parent.CommentTranslationToggle)
local getLineHeights = require(script.Parent.Parent.getLineHeights)

local Radius = Foundation.Enums.Radius
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType
local getRbxThumb = Foundation.Utility.getRbxThumb
local useComposedRef = ReactUtils.useComposedRef
local useTokens = Foundation.Hooks.useTokens

local function noop() end

local function CommentRowView(props)
	local tokens = useTokens()
	local actionsMenu = props.actionsMenu
	local deleteConfirmation = props.deleteConfirmation
	local translationToggle = props.translationToggle
	local translationToggle2
	if translationToggle ~= nil then
		translationToggle2 = React.createElement(CommentTranslationToggle, {
			commentId = props.commentId,
			isShowingTranslation = translationToggle.isShowingTranslation,
			onToggle = translationToggle.onToggle,
			LayoutOrder = if FFlagMomentsCommentRowRedesign then 3 else 5,
		})
	end

	local hasAnchorRef = actionsMenu ~= nil and actionsMenu.anchorRef ~= nil
	local flag = actionsMenu ~= nil and not hasAnchorRef

	local current, setCurrent = React.useState(nil)
	local ref = useComposedRef(props.gestureRef, setCurrent)
	local anchorRef = React.useMemo(function()
		return { current = current }
	end, { current })

	local phase
	if actionsMenu ~= nil and hasAnchorRef then
		phase = actionsMenu.isOpen and "Active" or props.isLongPressCharging and "Charging" or "Idle"
	end

	local isPinned = FFlagMomentsEngagementToasts and props.isPinned == true
	if isPinned and phase == nil then
		phase = "Idle"
	end
	local rbxThumb
	if props.avatarUserId ~= nil then
		rbxThumb = getRbxThumb(ThumbnailType.AvatarHeadShot, props.avatarUserId, ThumbnailSize.Medium)
	end

	local lineHeights = getLineHeights(
		if FFlagMomentsCommentRowRedesign then tokens.Typography.TitleMedium else tokens.Typography.TitleSmall
	)
	local v = FFlagMomentsCommentRowTrailingReaction and (flag or props.showReactionControl == true)
	local state, setState = React.useState(0)
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})
	local udim
	if FFlagMomentsCommentsAttachSheetScroller then
		local size_ = if FFlagMomentsCommentRowRedesign then tokens.Size.Size_800 else tokens.Size.Size_700
		local v2 = size_ + tokens.Gap.Medium
		if FFlagMomentsCommentRowTrailingReaction then
			if v then
				v2 += state + tokens.Gap.Medium
			end
		elseif actionsMenu ~= nil and not hasAnchorRef then
			v2 += tokens.Size.Size_600 + tokens.Gap.Medium
		end
		udim = UDim2.new(1, -v2, 0, 0)
	end

	return React.createElement(Foundation.View, {
		tag = "size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		GroupTransparency = props.GroupTransparency,
		testId = `moments-comment-row-{props.commentId}`,
	}, {
		Highlight = if phase ~= nil
			then React.createElement(CommentRowHighlight, {
				commentId = props.commentId,
				phase = phase,
				restStyle = if isPinned then tokens.Color.Shift.Shift_100 else nil,
			})
			else nil,

		Content = React.createElement(Foundation.View, {
			tag = {
				["row gap-medium size-full-0 auto-y padding-x-small padding-top-small"] = true,
				["padding-bottom-small"] = FFlagMomentsCommentRowRedesign or not props.showReactionControl,
			},
			ref = ref,
			onActivated = if props.isGestureSurfaceActive then noop else nil,
			onStateChanged = if props.isGestureSurfaceActive then props.onContentStateChanged else nil,
			stateLayer = if props.isGestureSurfaceActive then { affordance = StateLayerAffordance.None } else nil,
			selection = { Selectable = false },
			testId = `moments-comment-row-content-{props.commentId}`,
		}, {
			Avatar = React.createElement(Foundation.View, {
				tag = {
					["size-800-800"] = FFlagMomentsCommentRowRedesign,
					["size-700-700"] = not FFlagMomentsCommentRowRedesign,
				},
				LayoutOrder = 1,
				testId = if props.avatarUserId ~= nil
					then `moments-comment-avatar-{props.commentId}`
					else `moments-comment-avatar-fallback-{props.commentId}`,
			}, {
				Image = React.createElement(ImageWithSkeleton, {
					Image = rbxThumb,
					Size = UDim2.fromScale(1, 1),
					radius = Radius.Circle,
					backgroundStyle = props.avatarBackgroundStyle,
				}),
			}),
			TextColumn = React.createElement(Foundation.View, {
				tag = {
					["col auto-y"] = true,
					fill = not FFlagMomentsCommentsAttachSheetScroller,
					["gap-xsmall"] = FFlagMomentsCommentRowRedesign,
					["gap-small"] = not FFlagMomentsCommentRowRedesign,
				},
				Size = udim,
				LayoutOrder = 2,
				testId = `moments-comment-content-{props.commentId}`,
			}, {
				MainContent = React.createElement(Foundation.View, {
					tag = {
						["col size-full-0 auto-y"] = true,
						["gap-xxsmall"] = FFlagMomentsCommentRowRedesign,
						["gap-xsmall"] = not FFlagMomentsCommentRowRedesign,
					},
					LayoutOrder = 1,
					testId = `moments-comment-main-content-{props.commentId}`,
				}, {
					Header = React.createElement(Foundation.View, {
						tag = "row align-y-center gap-xsmall size-full-0 auto-y clip",
						LayoutOrder = 1,
						testId = `moments-comment-metadata-{props.commentId}`,
					}, {
						Author = if props.isAuthorLoading
							then React.createElement(Foundation.View, {
								Size = UDim2.fromOffset(tokens.Size.Size_2000, lineHeights),
								tag = "row align-y-center",
								LayoutOrder = 1,
							}, {
								Bar = React.createElement(Foundation.Skeleton, {
									Size = UDim2.new(1, 0, 0, tokens.Size.Size_300),
									radius = Radius.Medium,
									testId = `moments-comment-author-loading-{props.commentId}`,
								}),
							})
							else React.createElement(Foundation.Text, {
								tag = {
									["shrink auto-xy text-truncate-end"] = true,
									["text-title-medium content-emphasis"] = FFlagMomentsCommentRowRedesign,
									["text-title-small content-default"] = not FFlagMomentsCommentRowRedesign,
								},
								LayoutOrder = 1,
								Text = props.authorLabel,
								testId = `moments-comment-author-{props.commentId}`,
							}),
						Separator = if not FFlagMomentsCommentRowRedesign and props.metadataLabel ~= nil
							then React.createElement(Foundation.Text, {
								tag = "auto-xy text-body-small content-muted",
								LayoutOrder = 2,
								Text = "·",
							})
							else nil,

						Timestamp = if FFlagMomentsCommentRowRedesign
							then nil
							else React.createElement(Foundation.Text, {
								tag = "auto-xy text-body-small text-truncate-end content-muted",
								LayoutOrder = 3,
								Text = props.metadataLabel or "",
								testId = `moments-comment-timestamp-{props.commentId}`,
							}),
						HeaderAction = if not FFlagMomentsCommentRowRedesign and props.headerAction ~= nil
							then React.createElement(
								Foundation.View,
								{ tag = "auto-xy", LayoutOrder = 4 },
								{ Action = props.headerAction }
							)
							else nil,

						TranslationToggle = if FFlagMomentsCommentRowRedesign then nil else translationToggle2,
					}),
					Body = React.createElement(Foundation.Text, {
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
						LayoutOrder = 2,
						Text = props.bodyText or props.text,
						RichText = props.bodyText ~= nil,
						textStyle = props.bodyTextStyle
							or (if FFlagMomentsCommentRowRedesign then tokens.Color.Content.Default else tokens.Color.Content.Emphasis),
						ref = props.bodyRef,
						onAbsoluteSizeChanged = props.onBodyAbsoluteSizeChanged,
						testId = `moments-comment-body-{props.commentId}`,
					}),

					BodyMeasure = if props.bodyMeasureRef ~= nil
						then React.createElement(Foundation.Text, {
							tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left",
							LayoutOrder = 3,
							RichText = true,
							Visible = false,
							ref = props.bodyMeasureRef,
							testId = `moments-comment-body-measure-{props.commentId}`,
						})
						else nil,
				}),

				Reaction = if not FFlagMomentsCommentRowRedesign and props.showReactionControl
					then React.createElement(CommentReactionButton, {
						commentId = props.commentId,
						isReactionSelected = props.isReactionSelected == true,
						isReactionDisabled = props.isReactionDisabled == true,
						reactionCountLabel = props.reactionCountLabel or "0",
						isReactionCountHidden = props.isReactionCountHidden,
						onReactionActivated = props.onReactionActivated or noop,
						LayoutOrder = 2,
					})
					else nil,

				Footer = if FFlagMomentsCommentRowRedesign and (props.metadataLabel ~= nil or props.headerAction ~= nil or props.showReactionControl or translationToggle ~= nil)
					then React.createElement(Foundation.View, {
						tag = {
							["row align-y-center gap-small"] = true,
							["size-full-0 auto-y"] = not FFlagMomentsCommentRowTrailingReaction,

							["size-full-600"] = FFlagMomentsCommentRowTrailingReaction,
						},
						LayoutOrder = 2,
						testId = `moments-comment-footer-{props.commentId}`,
					}, {
						Metadata = React.createElement(Foundation.View, {
							tag = {
								["row align-y-center fill gap-small auto-y clip"] = true,
								wrap = translationToggle ~= nil,
							},
							LayoutOrder = 1,
							testId = `moments-comment-footer-metadata-{props.commentId}`,
						}, {
							Timestamp = if props.metadataLabel ~= nil
								then React.createElement(Foundation.Text, {
									tag = "auto-xy text-body-small text-truncate-end content-muted",
									LayoutOrder = 1,
									Text = props.metadataLabel,
									testId = `moments-comment-timestamp-{props.commentId}`,
								})
								else nil,

							HeaderAction = if props.headerAction ~= nil
								then React.createElement(
									Foundation.View,
									{ tag = "auto-xy", LayoutOrder = 2 },
									{ Action = props.headerAction }
								)
								else nil,

							TranslationToggle = translationToggle2,
						}),
						Reaction = if not FFlagMomentsCommentRowTrailingReaction and props.showReactionControl
							then React.createElement(CommentReactionButton, {
								commentId = props.commentId,
								isReactionSelected = props.isReactionSelected == true,
								isReactionDisabled = props.isReactionDisabled == true,
								reactionCountLabel = props.reactionCountLabel or "0",
								isReactionCountHidden = props.isReactionCountHidden,
								onReactionActivated = props.onReactionActivated or noop,
								LayoutOrder = 2,
							})
							else nil,
					})
					else nil,
			}),

			ActionsMenu = if not FFlagMomentsCommentRowTrailingReaction and actionsMenu ~= nil and not hasAnchorRef
				then React.createElement(CommentActionsMenu, {
					commentId = props.commentId,
					items = actionsMenu.items,
					isOpen = actionsMenu.isOpen,
					onButtonActivated = actionsMenu.onButtonActivated,
					onClose = actionsMenu.onClose,
					LayoutOrder = 3,
				})
				else nil,

			Trailing = if v
				then React.createElement(Foundation.View, {
					tag = "col align-x-right self-stretch auto-x",
					LayoutOrder = 3,
					onAbsoluteSizeChanged = if FFlagMomentsCommentsAttachSheetScroller then callback else nil,

					testId = `moments-comment-trailing-{props.commentId}`,
				}, {
					ActionsMenu = if actionsMenu ~= nil and not hasAnchorRef
						then React.createElement(CommentActionsMenu, {
							commentId = props.commentId,
							items = actionsMenu.items,
							isOpen = actionsMenu.isOpen,
							onButtonActivated = actionsMenu.onButtonActivated,
							onClose = actionsMenu.onClose,
							LayoutOrder = 1,
						})
						else nil,

					ReactionTopSpacer = if props.showReactionControl
						then React.createElement(Foundation.View, {
							tag = "grow",
							Size = UDim2.fromOffset(0, if flag then tokens.Gap.XSmall else 0),
							LayoutOrder = 2,
						})
						else nil,

					Reaction = if props.showReactionControl
						then React.createElement(CommentReactionButton, {
							commentId = props.commentId,
							isReactionSelected = props.isReactionSelected == true,
							isReactionDisabled = props.isReactionDisabled == true,
							reactionCountLabel = props.reactionCountLabel or "0",
							isReactionCountHidden = props.isReactionCountHidden,
							onReactionActivated = props.onReactionActivated or noop,

							rightInset = (tokens.Size.Size_600 - tokens.Size.Size_400) / 2,
							LayoutOrder = 3,
						})
						else nil,

					ReactionBottomSpacer = if props.showReactionControl
						then React.createElement(Foundation.View, {
							tag = "fill",
							Size = UDim2.fromOffset(
								0,
								if flag then tokens.Size.Size_600 + tokens.Gap.XSmall else 0
							),
							LayoutOrder = 4,
						})
						else nil,
				})
				else nil,
		}),

		RowActionsMenu = if actionsMenu ~= nil and hasAnchorRef and current ~= nil
			then React.createElement(CommentActionsMenu, {
				commentId = props.commentId,
				items = actionsMenu.items,
				isOpen = actionsMenu.isOpen,
				anchorRef = anchorRef,
				onButtonActivated = actionsMenu.onButtonActivated,
				onClose = actionsMenu.onClose,
			})
			else nil,

		DeleteConfirmation = if deleteConfirmation ~= nil
			then React.createElement(CommentDeleteConfirmationDialog, {
				commentId = props.commentId,
				onConfirm = deleteConfirmation.onConfirm,
				onCancel = deleteConfirmation.onCancel,
			})
			else nil,
	})
end

return CommentRowView