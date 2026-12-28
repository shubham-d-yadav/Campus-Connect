/**
 * CampusConnect - Client-Side Interactive Engine
 * Provides fast client-side filtering, form validation, and interactive feedback.
 */

document.addEventListener('DOMContentLoaded', function () {
    initMobileMenu();
    initClientFilter();
    initSaveButtons();
    initFormValidation();
    initShareButtons();
    initSkeletonPreloaders();
    initAntiScrapingSecurity();
});

/**
 * Mobile Navigation Drawer Toggle & Swipe-To-Dismiss
 */
function initMobileMenu() {
    const toggleBtn = document.getElementById('mobileMenuToggle');
    const drawer = document.getElementById('mobileNavDrawer');
    const overlay = document.getElementById('mobileDrawerOverlay');
    const closeBtn = document.getElementById('mobileDrawerClose');

    if (!drawer) return;

    function openMenu() {
        if (toggleBtn) {
            toggleBtn.classList.add('active');
            toggleBtn.setAttribute('aria-expanded', 'true');
        }
        drawer.classList.add('active');
        if (overlay) overlay.classList.add('active');
        document.body.style.overflow = 'hidden';
    }

    function closeMenu() {
        if (toggleBtn) {
            toggleBtn.classList.remove('active');
            toggleBtn.setAttribute('aria-expanded', 'false');
        }
        drawer.classList.remove('active');
        if (overlay) overlay.classList.remove('active');
        document.body.style.overflow = '';
    }

    window.openMobileMenu = openMenu;
    window.closeMobileMenu = closeMenu;
    window.toggleMobileMenu = function(e) {
        if (e && e.preventDefault) e.preventDefault();
        if (e && e.stopPropagation) e.stopPropagation();
        if (drawer.classList.contains('active')) {
            closeMenu();
        } else {
            openMenu();
        }
    };

    if (closeBtn) {
        closeBtn.addEventListener('click', function(e) {
            e.preventDefault();
            closeMenu();
        });
    }

    if (overlay) {
        overlay.addEventListener('click', function(e) {
            e.preventDefault();
            closeMenu();
        });
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && drawer.classList.contains('active')) {
            closeMenu();
        }
    });

    // Close when clicking any nav link inside drawer
    drawer.querySelectorAll('.mobile-nav-link').forEach(link => {
        link.addEventListener('click', closeMenu);
    });

    // Swipe-to-dismiss gesture on mobile (swipe right)
    let touchStartX = 0;
    let touchStartY = 0;
    drawer.addEventListener('touchstart', function(e) {
        if (e.touches && e.touches.length > 0) {
            touchStartX = e.touches[0].clientX;
            touchStartY = e.touches[0].clientY;
        }
    }, { passive: true });

    drawer.addEventListener('touchend', function(e) {
        if (e.changedTouches && e.changedTouches.length > 0) {
            const touchEndX = e.changedTouches[0].clientX;
            const touchEndY = e.changedTouches[0].clientY;
            if (touchEndX - touchStartX > 45 && Math.abs(touchEndY - touchStartY) < 80) {
                closeMenu();
            }
        }
    }, { passive: true });
}

/**
 * Real-time filter & search on event cards
 */
function initClientFilter() {
    const searchInput = document.getElementById('clientSearchInput');
    const deptSelect = document.getElementById('clientDeptSelect');
    const yearSelect = document.getElementById('clientYearSelect');
    const eventCards = document.querySelectorAll('.event-card-item');

    if (!eventCards.length) return;

    function applyFilter() {
        const query = searchInput ? searchInput.value.toLowerCase().trim() : '';
        const dept = deptSelect ? deptSelect.value.toLowerCase().trim() : 'all';
        const year = yearSelect ? yearSelect.value.toLowerCase().trim() : 'all';

        let visibleCount = 0;

        eventCards.forEach(card => {
            const title = card.getAttribute('data-title') || '';
            const organizer = card.getAttribute('data-organizer') || '';
            const category = card.getAttribute('data-category') || '';
            const cardDept = card.getAttribute('data-dept') || '';
            const cardYear = card.getAttribute('data-year') || '';

            const matchesSearch = !query || 
                title.includes(query) || 
                organizer.includes(query) || 
                category.includes(query);

            const matchesDept = (dept === 'all') || 
                cardDept.includes(dept) || 
                cardDept.includes('all');

            const matchesYear = (year === 'all') || 
                cardYear.includes(year) || 
                cardYear.includes('all');

            if (matchesSearch && matchesDept && matchesYear) {
                card.style.display = '';
                visibleCount++;
            } else {
                card.style.display = 'none';
            }
        });

        const noResultsMsg = document.getElementById('noResultsMsg');
        if (noResultsMsg) {
            noResultsMsg.style.display = visibleCount === 0 ? 'block' : 'none';
        }

        const countBadge = document.getElementById('resultsCountBadge');
        if (countBadge) {
            countBadge.innerText = visibleCount + ' events found';
        }
    }

    if (searchInput) {
        searchInput.addEventListener('input', applyFilter);
    }
    if (deptSelect) {
        deptSelect.addEventListener('change', applyFilter);
    }
    if (yearSelect) {
        yearSelect.addEventListener('change', applyFilter);
    }
}

/**
 * Handle bookmark / save events asynchronously
 */
function showCampusToast(message, type) {
    let container = document.getElementById('campusToastContainer');
    if (!container) {
        container = document.createElement('div');
        container.id = 'campusToastContainer';
        container.style.cssText = 'position:fixed; bottom:24px; right:24px; z-index:99999; display:flex; flex-direction:column; gap:10px; pointer-events:none;';
        document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    const isSuccess = (type === 'success');
    toast.style.cssText = 'pointer-events:auto; display:inline-flex; align-items:center; gap:10px; padding:12px 18px; border-radius:12px; font-size:0.875rem; font-weight:700; box-shadow:0 12px 32px rgba(8,44,80,0.25); transition:all 0.3s cubic-bezier(0.16,1,0.3,1); transform:translateY(20px); opacity:0; ' +
        (isSuccess ? 'background:#082c50; color:#ffffff; border:1px solid #38bdf8;' : 'background:#1e293b; color:#ffffff; border:1px solid #475569;');
    
    const iconHtml = isSuccess 
        ? '<span style="color:#38bdf8; font-size:1.1rem; line-height:1;">&#9829;</span>' 
        : '<span style="color:#94a3b8; font-size:1.1rem; line-height:1;">&#9825;</span>';
        
    toast.innerHTML = iconHtml + '<span>' + message + '</span>';
    container.appendChild(toast);

    requestAnimationFrame(() => {
        toast.style.transform = 'translateY(0)';
        toast.style.opacity = '1';
    });

    setTimeout(() => {
        toast.style.transform = 'translateY(10px)';
        toast.style.opacity = '0';
        setTimeout(() => { if (toast.parentElement) toast.parentElement.removeChild(toast); }, 350);
    }, 2800);
}

function initSaveButtons() {
    document.querySelectorAll('.btn-save-toggle').forEach(btn => {
        if (btn.hasAttribute('data-save-bound')) return;
        btn.setAttribute('data-save-bound', 'true');

        btn.addEventListener('click', function (e) {
            e.preventDefault();
            e.stopPropagation();

            const eventId = this.getAttribute('data-event-id');
            if (!eventId) return;

            // Micro interaction
            this.style.transform = 'scale(0.88)';
            setTimeout(() => { this.style.transform = ''; }, 160);

            const params = new URLSearchParams();
            params.append('eventId', eventId);
            params.append('ajax', 'true');
            if (typeof csrfToken !== 'undefined' && csrfToken) {
                params.append('csrfToken', csrfToken);
            }

            const targetUrl = (typeof contextPath !== 'undefined' ? contextPath : '') + '/toggle-save';

            fetch(targetUrl, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                    'X-CSRF-Token': (typeof csrfToken !== 'undefined') ? csrfToken : ''
                },
                body: params.toString()
            })
            .then(res => {
                if (res.redirected) {
                    window.location.href = res.url;
                    return null;
                }
                return res.json();
            })
            .then(data => {
                if (!data) return;
                const isSaved = data.saved;
                
                // Synchronize all buttons referencing this event ID
                document.querySelectorAll(`.btn-save-toggle[data-event-id="${eventId}"]`).forEach(b => {
                    const icon = b.querySelector('.save-icon');
                    const label = b.querySelector('.save-label');
                    if (isSaved) {
                        b.classList.add('saved');
                        b.setAttribute('title', 'Remove Bookmark');
                        if (icon) icon.innerHTML = '&#9829;'; // Filled heart
                        if (label) label.innerText = 'Saved';
                    } else {
                        b.classList.remove('saved');
                        b.setAttribute('title', 'Save Event');
                        if (icon) icon.innerHTML = '&#9825;'; // Outline heart
                        if (label) label.innerText = (label.getAttribute('data-unsaved-text') || 'Save');
                    }
                });

                // Dynamically sync all saved counter badges across the page
                const delta = isSaved ? 1 : -1;
                document.querySelectorAll('.saved-count-val').forEach(el => {
                    let num = parseInt(el.textContent.trim(), 10) || 0;
                    num = Math.max(0, num + delta);
                    el.textContent = num;
                });

                showCampusToast(isSaved ? 'Opportunity saved to your bookmarks!' : 'Event removed from saved bookmarks.', isSaved ? 'success' : 'info');
            })
            .catch(err => {
                console.error('Bookmark error:', err);
                showCampusToast('Please sign in to save opportunities to your profile.', 'info');
            });
        });
    });
}

/**
 * Form Validation
 */
function initFormValidation() {
    const regForm = document.getElementById('studentRegisterForm');
    if (regForm) {
        regForm.addEventListener('submit', function (e) {
            const pass = document.getElementById('regPassword').value;
            const confirm = document.getElementById('regConfirmPassword').value;

            if (pass !== confirm) {
                e.preventDefault();
                alert('Passwords do not match! Please check and try again.');
            }
        });
    }

    const eventForm = document.getElementById('createEventForm');
    if (eventForm) {
        eventForm.addEventListener('submit', function (e) {
            const title = document.getElementById('eventTitle').value.trim();
            const date = document.getElementById('eventDate').value;
            const venue = document.getElementById('eventVenue').value.trim();

            if (!title || !date || !venue) {
                e.preventDefault();
                alert('Please fill out Event Title, Event Date, and Venue.');
            }
        });
    }
}

/**
 * WhatsApp and Direct Share
 */
function initShareButtons() {
    const shareBtn = document.getElementById('btnShareWhatsApp');
    if (shareBtn) {
        shareBtn.addEventListener('click', function () {
            if (typeof openWhatsAppBroadcastModal === 'function') {
                openWhatsAppBroadcastModal();
                return;
            }
            const title = this.getAttribute('data-title') || '';
            const org = this.getAttribute('data-org') || 'LTCE Student Chapter';
            const date = this.getAttribute('data-date') || '';
            const venue = this.getAttribute('data-venue') || '';
            const benefits = this.getAttribute('data-benefits') || '';
            const attendance = this.getAttribute('data-attendance') || '';
            const url = window.location.href;

            let extraInfo = '';
            if (attendance) {
                const attText = (attendance.toLowerCase().includes('not provided') || attendance.toLowerCase().includes('no attendance')) ? 'Not Provided' : 'Official Attendance (Duty Leave) Provided ✅';
                extraInfo += `🎓 *Attendance:* ${attText}\n`;
            }
            if (benefits) {
                extraInfo += `🎁 *Perks & Swags:* ${benefits}\n`;
            }

            const text = encodeURIComponent(
                `🚀 *LOKMANYA TILAK COLLEGE OF ENGINEERING*\n` +
                `🏛 *${org}*\n` +
                `━━━━━━━━━━━━━━━━━━━━━━━━━\n` +
                `📢 *${title}*\n` +
                `━━━━━━━━━━━━━━━━━━━━━━━━━\n\n` +
                `🗓 *Date:* ${date}\n` +
                `📍 *Venue:* ${venue}\n` +
                (extraInfo ? `${extraInfo}\n` : '\n') +
                `👉 *Official Registration Link:*\n${url}\n\n` +
                `🖼 *ATTACHMENT NOTICE:*\n` +
                `👆 *Please check the official event flyer attached above!*\n` +
                `━━━━━━━━━━━━━━━━━━━━━━━━━\n` +
                `_Broadcasted via LTCE CampusConnect Portal_`
            );

            window.open(`https://api.whatsapp.com/send?text=${text}`, '_blank');
        });
    }

    const copyBtn = document.getElementById('btnCopyLink');
    if (copyBtn) {
        copyBtn.addEventListener('click', function () {
            navigator.clipboard.writeText(window.location.href).then(() => {
                const originalText = copyBtn.innerText;
                copyBtn.innerText = 'Copied to Clipboard!';
                setTimeout(() => {
                    copyBtn.innerText = originalText;
                }, 2000);
            });
        });
    }
}

/**
 * Filter events by selected campus club or organizing body
 */
function filterByClub(clubName) {
    const searchInput = document.getElementById('clientSearchInput');
    if (searchInput) {
        searchInput.value = clubName;
        // Trigger input event to invoke real-time client filter
        searchInput.dispatchEvent(new Event('input', { bubbles: true }));
        searchInput.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    } else {
        window.location.href = contextPath + '/dashboard?search=' + encodeURIComponent(clubName);
    }
}



/**
 * YouTube / MNC-Grade Skeleton Shimmer Preloader Engine
 * Handles slow 3G network conditions, prevents Cumulative Layout Shift (CLS),
 * and provides continuous user engagement while images and resources stream.
 */
function initSkeletonPreloaders() {
    const cardMediaList = document.querySelectorAll('.event-card-media, .club-card-banner, .featured-card, .ticket-banner-wrap, .card-media-wrap, .details-banner-wrapper');
    cardMediaList.forEach(wrap => {
        const img = wrap.querySelector('img');
        if (!img) return;

        if (!img.complete) {
            wrap.classList.add('skeleton-shimmer');
            img.classList.add('img-loading');

            const onImgFinish = function() {
                wrap.classList.remove('skeleton-shimmer');
                img.classList.remove('img-loading');
                img.classList.add('img-loaded');
            };

            img.addEventListener('load', onImgFinish, { once: true });
            img.addEventListener('error', onImgFinish, { once: true });
        } else {
            img.classList.add('img-loaded');
        }
    });
}

/**
 * Global utility to generate YouTube-style skeleton shimmer cards dynamically
 */
window.renderSkeletonCards = function(count) {
    let html = '';
    const n = count || 6;
    for (let i = 0; i < n; i++) {
        html += '<div class="skeleton-card" aria-hidden="true">'
            + '<div class="skeleton-media skeleton-shimmer"></div>'
            + '<div class="skeleton-card-body">'
            + '<div class="skeleton-pill skeleton-shimmer"></div>'
            + '<div class="skeleton-title skeleton-shimmer"></div>'
            + '<div class="skeleton-desc skeleton-shimmer"></div>'
            + '<div class="skeleton-desc short skeleton-shimmer"></div>'
            + '<div class="skeleton-meta-row">'
            + '<div class="skeleton-meta-badge skeleton-shimmer"></div>'
            + '<div class="skeleton-meta-badge skeleton-shimmer"></div>'
            + '</div>'
            + '<div class="skeleton-footer-bar">'
            + '<div class="skeleton-pill skeleton-shimmer" style="width:70px;"></div>'
            + '<div class="skeleton-pill skeleton-shimmer" style="width:85px;"></div>'
            + '</div>'
            + '</div>'
            + '</div>';
    }
    return html;
};

/**
 * Institutional Security & Anti-Scraping Protection
 * Displays enterprise security warning, prevents casual offline page copying,
 * and defends institutional ownership on public networks.
 */
function initAntiScrapingSecurity() {
    // 1. MNC-Grade Console Security Notice
    try {
        console.log(
            "%c[!] STOP - CAMPUSCONNECT LTCE SECURITY NOTICE",
            "color: #ef4444; font-size: 20px; font-weight: 900; background: #0f172a; padding: 6px 12px; border-radius: 4px;"
        );
        console.log(
            "%cThis web application and student data infrastructure is the intellectual property of Lokmanya Tilak College of Engineering (LTCE).\n" +
            "Unauthorized mirroring, scraping, or copying of assets is strictly prohibited.\n" +
            "Official Institutional Portal: https://campus-connect-ltceclg.vercel.app\n" +
            "Audit ID: LTCE-SEC-VERCEL-2026",
            "color: #3b82f6; font-size: 12px; font-weight: 600; line-height: 1.5;"
        );
    } catch (e) {}

    // 2. Intercept common offline-scraping shortcuts (Ctrl+S, Ctrl+U, F12, Ctrl+Shift+I/J/C)
    document.addEventListener('keydown', function (e) {
        const isCtrl = e.ctrlKey || e.metaKey;
        const key = e.key ? e.key.toLowerCase() : '';
        const activeTag = document.activeElement ? document.activeElement.tagName.toLowerCase() : '';
        const isEditable = activeTag === 'input' || activeTag === 'textarea';

        // Block Save Page (Ctrl+S)
        if (isCtrl && key === 's' && !isEditable) {
            e.preventDefault();
            if (window.showToast) {
                window.showToast('Offline saving is restricted on the official portal for data security.', 'info');
            }
            return false;
        }

        // Block View Source (Ctrl+U)
        if (isCtrl && key === 'u' && !isEditable) {
            e.preventDefault();
            if (window.showToast) {
                window.showToast('Direct page source downloading is disabled under institutional policy.', 'info');
            }
            return false;
        }

        // Intercept DevTools shortcuts on public interface
        if (e.key === 'F12' || (isCtrl && e.shiftKey && (key === 'i' || key === 'j' || key === 'c'))) {
            if (window.showToast) {
                window.showToast('Developer inspect shortcut intercepted: CampusConnect Institutional Security Active.', 'info');
            }
        }
    });

    // 3. Prevent right-click context menu image extraction on posters and banners
    document.querySelectorAll('.event-card-media, .featured-card, .hero-ticket-card, .ticket-banner-wrap').forEach(function(el) {
        el.addEventListener('contextmenu', function(e) {
            e.preventDefault();
            if (window.showToast) {
                window.showToast('Asset extraction restricted: Copyright Lokmanya Tilak College of Engineering.', 'info');
            }
            return false;
        });
    });

    // 4. Client-Side Domain Integrity & Mirror Kill Switch
    // If loaded on an unauthorized mirror (e.g. any third-party vercel, netlify, or github.io domain),
    // immediately self-destruct mirror DOM and redirect to authentic portal
    try {
        const hostname = window.location.hostname.toLowerCase();
        const isAllowedDomain = (hostname === 'campus-connect-ltceclg.vercel.app' || 
                                 hostname === 'localhost' || 
                                 hostname === '127.0.0.1' || 
                                 hostname.endsWith('.onrender.com'));
        if (!isAllowedDomain && (hostname.endsWith('.vercel.app') || hostname.endsWith('.netlify.app') || hostname.endsWith('.github.io'))) {
            document.documentElement.innerHTML = '<div style="display:flex;align-items:center;justify-content:center;height:100vh;font-family:sans-serif;background:#082c50;color:#ffffff;text-align:center;padding:24px;"><div><h2>⚠️ Unauthorized Mirror Detected</h2><p>Redirecting to official CampusConnect portal...</p></div></div>';
            window.location.replace('https://campus-connect-ltceclg.vercel.app' + window.location.pathname + window.location.search);
        }
    } catch (e) {}

    // 5. Disable ghost drag on posters and cards to prevent quick image dragging to desktop
    document.querySelectorAll('.event-card-media img, .featured-card img, .hero-ticket-card img, .ticket-banner-img').forEach(function(img) {
        img.setAttribute('draggable', 'false');
        img.addEventListener('dragstart', function(e) {
            e.preventDefault();
        });
    });

    // 6. Append Institutional Copyright Attribution on Text Copy
    document.addEventListener('copy', function(e) {
        const sel = window.getSelection();
        if (sel && sel.toString().trim().length > 40) {
            const attribution = '\n\n[Source: Official CampusConnect • Lokmanya Tilak College of Engineering • https://campus-connect-ltceclg.vercel.app]';
            if (e.clipboardData) {
                e.clipboardData.setData('text/plain', sel.toString() + attribution);
                e.preventDefault();
            }
        }
    });
}
