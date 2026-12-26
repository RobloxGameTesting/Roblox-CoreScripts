local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagMomentsCommentRowRedesign = require(Moments.Flags.FFlagMomentsCommentRowRedesign)
local FFlagMomentsCommentRowTrailingReaction = require(Moments.Flags.FFlagMomentsCommentRowTrailingReaction)
local getLineHeights = require(script.Parent.getLineHeights)

local Skeleton = Foundation.Skeleton
local View = Foundation.View

local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local function CommentRowSkeletonView(props)
	local tokens = useTokens()
	local size_300 = tokens.Size.Size_300
	local lineHeights = getLineHeights(
		if FFlagMomentsCommentRowRedesign then tokens.Typography.TitleMedium else tokens.Typography.TitleSmall
	)
	local size_ = if FFlagMomentsCommentRowRedesign then tokens.Size.Size_800 else tokens.Size.Size_700
	local lineHeights2, v = getLineHeights(tokens.Typography.BodyMedium)

	local children = {}
	for layoutOrder, xScale in props.bodyLineWidths do
		children[`Line{layoutOrder}`] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, 0, 0, if layoutOrder == 1 then lineHeights2 else v),
			tag = "row align-y-center",
		}, {
			Bar = React.createElement(Skeleton, {
				Size = UDim2.new(xScale, 0, 0, size_300),
				radius = Radius.Medium,
				testId = `{props.testId}--body-line-{layoutOrder}`,
			}),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = {
			["row gap-medium size-full-0 auto-y padding-top-small"] = true,
			["padding-bottom-small"] = FFlagMomentsCommentRowRedesign,
		},
		testId = props.testId,
	}, {
		Avatar = React.createElement(Skeleton, {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(size_, size_),
			radius = Radius.Circle,
			testId = `{props.testId}--avatar`,
		}),
		TextColumn = React.createElement(View, {
			LayoutOrder = 2,
			tag = {
				["col fill auto-y"] = true,
				["gap-xsmall"] = FFlagMomentsCommentRowRedesign,
				["gap-small"] = not FFlagMomentsCommentRowRedesign,
			},
		}, {
			MainContent = React.createElement(View, {
				LayoutOrder = 1,
				tag = {
					["col size-full-0 auto-y"] = true,
					["gap-xxsmall"] = FFlagMomentsCommentRowRedesign,
					["gap-xsmall"] = not FFlagMomentsCommentRowRedesign,
				},
			}, {
				Header = React.createElement(View, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, lineHeights),
					tag = "row align-y-center gap-medium",
				}, {
					Author = React.createElement(Skeleton, {
						LayoutOrder = 1,
						Size = UDim2.fromOffset(props.authorWidth, size_300),
						radius = Radius.Medium,
						testId = `{props.testId}--author`,
					}),
					Timestamp = if FFlagMomentsCommentRowRedesign
						then nil
						else React.createElement(Skeleton, {
							LayoutOrder = 2,
							Size = UDim2.fromOffset(props.timestampWidth, size_300),
							radius = Radius.Medium,
							testId = `{props.testId}--timestamp`,
						}),
				}),
				Body = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col size-full-0 auto-y" },
					children
				),
			}),
			Reaction = if FFlagMomentsCommentRowRedesign
				then nil
				else React.createElement(View, {
					LayoutOrder = 2,
					tag = "row align-y-center gap-xsmall auto-xy padding-bottom-small",
					testId = `{props.testId}--reaction`,
				}, {
					Icon = React.createElement(Skeleton, {
						LayoutOrder = 1,
						Size = UDim2.fromOffset(tokens.Size.Size_500, tokens.Size.Size_500),
						radius = Radius.Circle,
					}),
					Count = React.createElement(Skeleton, {
						LayoutOrder = 2,
						Size = UDim2.fromOffset(tokens.Size.Size_400, size_300),
						radius = Radius.Medium,
					}),
				}),

			Footer = if FFlagMomentsCommentRowRedesign
				then React.createElement(View, {
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_600),
					tag = "row align-y-center gap-small",
					testId = `{props.testId}--footer`,
				}, {
					Timestamp = React.createElement(
						View,
						{ LayoutOrder = 1, tag = "row align-y-center fill auto-y" },
						{
							Bar = React.createElement(Skeleton, {
								Size = UDim2.fromOffset(props.timestampWidth, size_300),
								radius = Radius.Medium,
								testId = `{props.testId}--timestamp`,
							}),
						}
					),
					Reaction = if FFlagMomentsCommentRowTrailingReaction
						then nil
						else React.createElement(View, {
							LayoutOrder = 2,
							tag = "row align-y-center gap-xsmall auto-xy padding-right-small",
							testId = `{props.testId}--reaction`,
						}, {
							Icon = React.createElement(Skeleton, {
								LayoutOrder = 1,
								Size = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400),
								radius = Radius.Circle,
							}),
							Count = React.createElement(Skeleton, {
								LayoutOrder = 2,
								Size = UDim2.fromOffset(tokens.Size.Size_400, size_300),
								radius = Radius.Medium,
								testId = `{props.testId}--reaction-count`,
							}),
						}),
				})
				else nil,
		}),

		Trailing = if FFlagMomentsCommentRowTrailingReaction
			then React.createElement(
				View,
				{ LayoutOrder = 3, tag = "col align-x-right align-y-center self-stretch auto-x" },
				{
					Reaction = React.createElement(View, {
						tag = "row align-y-center gap-xsmall auto-xy",
						padding = {
							right = UDim.new(0, (tokens.Size.Size_600 - tokens.Size.Size_400) / 2),
						},
						testId = `{props.testId}--reaction`,
					}, {
						Icon = React.createElement(Skeleton, {
							LayoutOrder = 1,
							Size = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400),
							radius = Radius.Circle,
						}),
						Count = React.createElement(Skeleton, {
							LayoutOrder = 2,
							Size = UDim2.fromOffset(tokens.Size.Size_400, size_300),
							radius = Radius.Medium,
							testId = `{props.testId}--reaction-count`,
						}),
					}),
				}
			)
			else nil,
	})
end

return CommentRowSkeletonView