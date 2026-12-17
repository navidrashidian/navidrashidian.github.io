(() => {
    const post = document.querySelector(".post");
    if (!post) return;

    const prose = post.querySelector(".post-prose");
    const sections = post.querySelector(".post-sections");
    const sectionLinks = [...post.querySelectorAll(".post-toc a[href^='#']")];
    const headings = sectionLinks.map(link =>
        document.getElementById(decodeURIComponent(link.hash.slice(1)))
    );
    const endnotes = prose.querySelector("section.footnotes");
    const originalList = endnotes?.querySelector("ol");
    const notes = originalList ? [...originalList.children] : [];
    const rail = post.querySelector(".post-sidenotes");
    const noteGap = 16;
    const sectionOffset = 120;
    const references = new Map();
    let wideMode;
    let sideList;
    let frame;

    for (const reference of prose.querySelectorAll("a.footnote-ref")) {
        const id = decodeURIComponent(reference.hash.slice(1));
        if (!references.has(id)) references.set(id, reference);
    }

    function markSection() {
        let active = 0;
        headings.forEach((heading, index) => {
            if (heading && heading.getBoundingClientRect().top <= sectionOffset) active = index;
        });
        if (window.scrollY > 0 && window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 2) {
            active = headings.length - 1;
        }
        sectionLinks.forEach((link, index) => {
            if (index === active) link.setAttribute("aria-current", "location");
            else link.removeAttribute("aria-current");
        });
    }

    function placeNotes() {
        if (!wideMode || !rail || !notes.length) return;
        const origin = rail.getBoundingClientRect().top;
        let bottom = -noteGap;
        for (const note of notes) {
            const reference = references.get(note.id);
            const preferred = reference ? reference.getBoundingClientRect().top - origin : 0;
            const top = Math.max(0, preferred, bottom + noteGap);
            note.style.top = `${top}px`;
            bottom = top + note.getBoundingClientRect().height;
        }
        rail.style.minHeight = `${Math.ceil(bottom)}px`;
    }

    function update() {
        frame = null;
        changeLayout();
        placeNotes();
        markSection();
    }

    function schedule() {
        if (!frame) frame = window.requestAnimationFrame(update);
    }

    function changeLayout() {
        // CSS decides when there is enough room for the sidebars.
        const nextMode = getComputedStyle(post).getPropertyValue("--post-wide").trim() === "1";
        if (nextMode === wideMode) return;
        wideMode = nextMode;
        if (sections) sections.open = wideMode;
        if (rail && notes.length) {
            if (wideMode) {
                if (!sideList) {
                    sideList = document.createElement("ol");
                    sideList.className = "post-sidenotes-list";
                    rail.append(sideList);
                }
                sideList.append(...notes);
                rail.hidden = false;
                endnotes.hidden = true;
            } else {
                originalList.append(...notes);
                notes.forEach(note => note.style.removeProperty("top"));
                rail.style.removeProperty("min-height");
                rail.hidden = true;
                endnotes.hidden = false;
            }
        }
    }

    window.addEventListener("resize", schedule);
    window.addEventListener("scroll", schedule, { passive: true });
    window.addEventListener("load", schedule);
    if (window.ResizeObserver) {
        const observer = new ResizeObserver(schedule);
        observer.observe(prose);
        notes.forEach(note => observer.observe(note));
    }
    if (document.fonts) document.fonts.ready.then(schedule);
    schedule();
})();
