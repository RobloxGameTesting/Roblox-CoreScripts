local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)
local GetFFlagDevConsoleVoiceDebugRoleSwitcher = require(script.Parent.Parent.GetFFlagDevConsoleVoiceDebugRoleSwitcher)
local VoiceDebugViewerRole = require(script.Parent.VoiceDebugViewerRole)
local VoiceDebugRoleConstants = require(script.Parent.VoiceDebugRoleConstants)

local texts = {
	[VoiceDebugViewerRole.Player] = VoiceDebugRoleConstants.Text.RoleSwitcherPlayer,
	[VoiceDebugViewerRole.Creator] = VoiceDebugRoleConstants.Text.RoleSwitcherCreator,
	[VoiceDebugViewerRole.Builder] = VoiceDebugRoleConstants.Text.RoleSwitcherBuilder,
}

local function Segment(selectedRole, flag: boolean, layoutOrder: number, fn)
	return Roact.createElement("TextButton", {
		Text = texts[selectedRole] or selectedRole,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, VoiceDebugRoleConstants.ROLE_SWITCHER_SEGMENT_HEIGHT),
		LayoutOrder = layoutOrder,
		Font = Constants.Font.MainWindow,
		TextSize = Constants.DefaultFontSize.MainWindow + VoiceDebugRoleConstants.ROLE_SWITCHER_TEXT_SIZE_DELTA,
		TextColor3 = if flag then Constants.Color.Text else Constants.Color.BorderGray,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		[Roact.Event.Activated] = fn,
	}, {
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, VoiceDebugRoleConstants.ROLE_SWITCHER_SEGMENT_PADDING_X),
			PaddingRight = UDim.new(0, VoiceDebugRoleConstants.ROLE_SWITCHER_SEGMENT_PADDING_X),
		}),
		Underline = if flag
			then Roact.createElement("Frame", {
				AnchorPoint = Vector2.new(VoiceDebugRoleConstants.ROLE_SWITCHER_UNDERLINE_ANCHOR_X, 1),
				Position = UDim2.new(VoiceDebugRoleConstants.ROLE_SWITCHER_UNDERLINE_ANCHOR_X, 0, 1, 0),
				Size = UDim2.new(
					1,
					-VoiceDebugRoleConstants.ROLE_SWITCHER_UNDERLINE_INSET,
					0,
					VoiceDebugRoleConstants.ROLE_SWITCHER_UNDERLINE_HEIGHT
				),
				BackgroundColor3 = Constants.Color.SelectedBlue,
				BorderSizePixel = 0,
			})
			else nil,
	})
end

local function VoiceDebugRoleSwitcher(props)
	if not GetFFlagDevConsoleVoiceDebugRoleSwitcher() then
		return nil
	end
	local permittedRoles = VoiceDebugViewerRole.permittedRoles(props.tabRole)
	if #permittedRoles < VoiceDebugRoleConstants.MIN_SWITCHABLE_ROLES then
		return nil
	end

	local segments = {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for k, selectedRole in permittedRoles do
		local flag = props.selectedRole == selectedRole
		segments[selectedRole] = Segment(selectedRole, flag, k, function()
			if not flag then
				props.onRoleSelected(selectedRole)
			end
		end)
	end

	return Roact.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, VoiceDebugRoleConstants.ROLE_SWITCHER_SEGMENT_HEIGHT),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, segments)
end

return VoiceDebugRoleSwitcher