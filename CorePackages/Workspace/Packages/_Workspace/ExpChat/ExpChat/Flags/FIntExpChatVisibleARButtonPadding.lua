local ExpChat = script:FindFirstAncestor("ExpChat")
local FFlagExpChatScrollbarInset = require(ExpChat.Flags.FFlagExpChatScrollbarInset)

local defineFastInt = game:DefineFastInt("ExpChatVisibleARButtonPadding", 42)

local defineFastInt2 = game:DefineFastInt("ExpChatVisibleARButtonPaddingInset", 34)

return if FFlagExpChatScrollbarInset then defineFastInt2 else defineFastInt