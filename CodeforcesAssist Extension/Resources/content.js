const problemStatement = document.querySelector(".problem-statement");
const secondLevelMenu = document.querySelector(".second-level-menu-list");

if (problemStatement && secondLevelMenu) {
    const content = document.createElement("div");
    content.id = "panel-content";
    problemStatement.parentNode.insertBefore(content, problemStatement);
    content.appendChild(problemStatement);

    const problemsLi = secondLevelMenu.querySelector("li.current, li.selectedLava");
    const hintsLi = document.createElement("li");
    const hintsLink = document.createElement("a");
    hintsLink.href = "#";
    hintsLink.textContent = "Hints";
    hintsLi.appendChild(hintsLink);

    if (problemsLi?.nextSibling) {
        secondLevelMenu.insertBefore(hintsLi, problemsLi.nextSibling);
    } else {
        secondLevelMenu.appendChild(hintsLi);
    }

    let activeTab = null;
    let cachedHintsHtml = null;

    const problemTitle = problemStatement.querySelector(".title")?.textContent || "Hints";
    const headerEl = problemStatement.querySelector(".header");
    const headerHtml = headerEl ? headerEl.innerHTML : `<div class="title">${problemTitle}</div>`;

    function buildHeaderHtml() {
        return `<div class="problem-statement"><div class="header">${headerHtml}</div>`;
    }

    function buildLoadingHtml() {
        return `${buildHeaderHtml()}
            <div style="text-align:center; padding:2em; color:#888;">
                <div>Generating hints…</div>
                <div style="margin-top:0.5em; font-size:0.85em;">This may take a few seconds</div>
            </div></div>`;
    }

    // Preload hints on page load
    browser.runtime.sendMessage({ type: "generateHints" }).then((response) => {
        if (!response.error) cachedHintsHtml = buildHintsHtml(response);
    });

    function buildHintsHtml(response) {
        const spoilers = response.hints.map((hint, i) => `
            <div class="spoiler">
                <b class="spoiler-title">Hint ${i + 1}</b>
                <div class="spoiler-content" style="display: none;"><p>${hint}</p></div>
            </div>`).join("");
        return `${buildHeaderHtml()}${spoilers}</div>`;
    }

    function setActiveTab(tabId, li) {
        if (activeTab === tabId) return;
        activeTab = tabId;
        secondLevelMenu.querySelectorAll("li").forEach((l) =>
            l.classList.remove("current", "selectedLava")
        );
        li.classList.add("current", "selectedLava");
    }

    function bindSpoilers() {
        content.querySelectorAll(".spoiler .spoiler-title").forEach((title) => {
            title.style.cursor = "pointer";
            title.addEventListener("click", () => {
                const spoiler = title.parentElement;
                const spoilerContent = spoiler.querySelector(".spoiler-content");
                const isOpen = spoiler.classList.toggle("spoiler-open");
                spoilerContent.style.display = isOpen ? "block" : "none";
            });
        });
    }

    hintsLink.addEventListener("click", (e) => {
        e.preventDefault();
        setActiveTab("hints", hintsLi);

        if (cachedHintsHtml) {
            content.innerHTML = cachedHintsHtml;
            bindSpoilers();
        } else {
            content.innerHTML = buildLoadingHtml();
            browser.runtime.sendMessage({ type: "generateHints" }).then((response) => {
                if (response.error) {
                    content.innerHTML = `<p style="color:red;">${response.error}</p>`;
                } else {
                    cachedHintsHtml = buildHintsHtml(response);
                    content.innerHTML = cachedHintsHtml;
                    bindSpoilers();
                }
            });
        }
    });

    // Restore problem statement when clicking original menu items
    secondLevelMenu.querySelectorAll("li").forEach((li) => {
        if (li === hintsLi) return;
        const link = li.querySelector("a");
        if (!link) return;

        link.addEventListener("click", (e) => {
            if (!activeTab) return;
            e.preventDefault();
            activeTab = null;
            content.innerHTML = "";
            content.appendChild(problemStatement);
            secondLevelMenu.querySelectorAll("li").forEach((l) =>
                l.classList.remove("current", "selectedLava")
            );
            li.classList.add("current", "selectedLava");
        });
    });
}

// Notify background to parse URL and fetch problem metadata
browser.runtime.sendMessage({ type: "problemPage", url: window.location.href });
