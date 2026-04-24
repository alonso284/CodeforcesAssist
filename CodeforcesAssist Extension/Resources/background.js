browser.runtime.onMessage.addListener((request, sender, sendResponse) => {
    if (request.type === "problemPage") {
        return browser.runtime.sendNativeMessage("application.id", request).then((parsed) =>
            browser.runtime.sendNativeMessage("application.id", {
                type: "getProblemInfo",
                contestId: parsed.contestId,
                index: parsed.index
            })
        );
    }

    if (request.type === "generateHints") {
        return browser.runtime.sendNativeMessage("application.id", { type: "generateHints" });
    }
});
