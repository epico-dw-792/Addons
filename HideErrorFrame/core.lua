local frame=CreateFrame("Frame");
frame:RegisterEvent("VARIABLES_LOADED");
-- 1.12: handler gets no arguments (this/event are globals); the frame is hidden directly instead of
-- typing "/script UIErrorsFrame:Hide()" into DEFAULT_CHAT_FRAME.editBox (no such field in 1.12, the
-- single edit box is ChatFrameEditBox) and sending it through the chat edit box.
frame:SetScript("OnEvent",function()
	if UIErrorsFrame then UIErrorsFrame:Hide() end
	frame:UnregisterEvent("VARIABLES_LOADED");
end);
