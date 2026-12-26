local CorePackages = game:GetService("CorePackages")

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local Foundation = require(CorePackages.Packages.Foundation)
local Localization = require(CorePackages.Workspace.Packages.Localization)
local SettingReactView = require(CorePackages.Workspace.Packages.SettingReactView)
local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)

local parent = script.Parent.Parent
local InExperienceMenuReact = require(parent.InExperienceMenuReact)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local useLocalization = Localization.Hooks.useLocalization
local HeaderText = SettingReactView.HeaderText
local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function HeaderTextContainer(props)
	local localization = useLocalization({ headerText = props.text })
	local tokens = useTokens()
	return React.createElement(View, {
		tag = "auto-xy",
		padding = {
			left = UDim.new(0, 10),
			bottom = UDim.new(0, tokens.Padding.Small),
		},
	}, {
		Text = React.createElement(HeaderText, { text = localization.headerText }),
	})
end

local function renderSettingsHeader(data)
	local frame = Create("Frame")({
		Name = "HeaderWrapper",
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = data.layoutOrder,
		Parent = data.parent,
	})

	local root
	SettingsShowSignal:connect(function(flag)
		if not flag then
			if root then
				root:unmount()
				root = nil
				frame.Parent = nil
			end
			return
		end

		frame.Parent = data.parent
		root = ReactRoblox.createRoot(frame)
		root:render(React.createElement(InExperienceMenuReact, nil, {
			HeaderTextContainer = React.createElement(HeaderTextContainer, {
				text = data.headerText,
			}),
		}))
	end)

	return frame
end

return renderSettingsHeader