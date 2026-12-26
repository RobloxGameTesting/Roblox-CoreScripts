local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local ModelViewport = require(parent.ModelViewport)
local React = require(parent.React)

local View = Foundation.View
local Loading = Foundation.Loading

local function AvatarPreviewView(props)
	return React.createElement(View, {
		tag = "size-full",
		LayoutOrder = props.LayoutOrder,
		testId = "avatar-workshop-avatar-preview-view",
	}, {
		SceneContainer = React.createElement(View, {
			tag = "size-full",
			Visible = not props.isLoading,
			testId = "avatar-workshop-avatar-preview-scene",
		}, {
			Scene = React.createElement(ModelViewport.ModelViewportView, {
				sceneRefs = props.sceneRefs,
				inputHandlers = props.inputHandlers,
			}),
		}),
		LoadingContainer = if props.isLoading
			then React.createElement(
				View,
				{ tag = "row align-x-center align-y-center size-full" },
				{ Loading = React.createElement(Loading) }
			)
			else nil,
	})
end

return AvatarPreviewView