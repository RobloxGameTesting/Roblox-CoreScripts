local GuiService = game:GetService("GuiService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useBinding = React.useBinding
local useContext = React.useContext
local useEffect = React.useEffect

local UIBlox = require(parent.UIBlox)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector

local Responsive = require(parent.Responsive)
local useOrientation = Responsive.useOrientation

local ParentContainerContext = require(AppChat.Contexts.ParentContainer.ParentContainerContext)
local getFFlagAppChatInExperienceTabBarAdjustment = require(AppChat.Flags.getFFlagAppChatInExperienceTabBarAdjustment)
local toScreenGuiPosition = require(AppChat.Contexts.ParentContainer.toScreenGuiPosition)
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local function useParentContainerExtents()
	local parentContainer = useContext(ParentContainerContext).getParentContainer()
	local layerCollector = useLayerCollector()
	local orientation = if not getFFlagAppChatInExperienceTabBarAdjustment() then useOrientation() else nil

	local state, setState = useBinding(if parentContainer then parentContainer.AbsoluteSize else Vector2.zero)

	local state2, setState2 = useBinding(if parentContainer then parentContainer.AbsolutePosition else Vector2.zero)

	local isLandscape =
		if not getFFlagAppChatInExperienceTabBarAdjustment() then orientation == Responsive.Keys.Landscape else nil

	useEffect(
		function()
			if parentContainer then
				local safeZoneOffsetsChangedConnection, ignoreGuiInsetChangedConnection

				local function fn(vector, zero, vector_2): Vector2 -- 2 equivalent calls inferred from this helper
					return Vector2.new(
						math.clamp(vector.X, zero.X, vector_2.X),
						math.clamp(vector.Y, zero.Y, vector_2.Y)
					)
				end

				local function onSafeZoneOffsetsChanged()
					local absoluteSize = parentContainer.AbsoluteSize
					local absolutePosition = parentContainer.AbsolutePosition
					local absoluteSize2 = layerCollector.absoluteSize
					local vector2 = Vector2.zero

					if FFlagKeepSideSheetOpenBesideMenu then
						local screenGui = parentContainer:FindFirstAncestorWhichIsA("ScreenGui")
						if screenGui and screenGui.IgnoreGuiInset then
							local guiInset = GuiService:GetGuiInset()
							absolutePosition = toScreenGuiPosition(absolutePosition, guiInset)
						end
					end

					if not getFFlagAppChatInExperienceTabBarAdjustment() and isLandscape then
						vector2 = Vector2.new(0, GuiService:GetSafeZoneOffsets().bottom)
					end

					absoluteSize2 -= vector2

					local result = fn(absolutePosition, Vector2.zero, absoluteSize2) -- inferred equivalent call

					local result2 = fn(absoluteSize, Vector2.zero, absoluteSize2 - result) -- inferred equivalent call

					setState(result2)
					setState2(result)
				end

				local absoluteSizeChangedConnection = parentContainer:GetPropertyChangedSignal("AbsoluteSize")
					:Connect(onSafeZoneOffsetsChanged)

				local absolutePositionChangedConnection = parentContainer:GetPropertyChangedSignal("AbsolutePosition")
					:Connect(onSafeZoneOffsetsChanged)
				if FFlagKeepSideSheetOpenBesideMenu then
					local screenGui = parentContainer:FindFirstAncestorWhichIsA("ScreenGui")
					if screenGui then
						ignoreGuiInsetChangedConnection = screenGui:GetPropertyChangedSignal("IgnoreGuiInset")
							:Connect(onSafeZoneOffsetsChanged)
					end
				end
				if not getFFlagAppChatInExperienceTabBarAdjustment() then
					safeZoneOffsetsChangedConnection = GuiService.SafeZoneOffsetsChanged:Connect(onSafeZoneOffsetsChanged)
				end

				onSafeZoneOffsetsChanged()

				return function()
					if absoluteSizeChangedConnection and absoluteSizeChangedConnection.Connected then
						absoluteSizeChangedConnection:Disconnect()
					end
					if absolutePositionChangedConnection and absolutePositionChangedConnection.Connected then
						absolutePositionChangedConnection:Disconnect()
					end
					if
						FFlagKeepSideSheetOpenBesideMenu
						and ignoreGuiInsetChangedConnection
						and ignoreGuiInsetChangedConnection.Connected
					then
						ignoreGuiInsetChangedConnection:Disconnect()
					end
					if
						not getFFlagAppChatInExperienceTabBarAdjustment()
						and safeZoneOffsetsChangedConnection
						and safeZoneOffsetsChangedConnection.Connected
					then
						safeZoneOffsetsChangedConnection:Disconnect()
					end
				end
			end

			return function() end
		end,
		{
			parentContainer,
			setState,
			setState2,
			layerCollector.absoluteSize,
			isLandscape,
		}
	)

	return state, state2
end

return useParentContainerExtents