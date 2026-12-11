import { createRouter, createWebHashHistory } from 'vue-router'

// Hash history: extension pages have no server to resolve deep links.
export const router = createRouter({
  history: createWebHashHistory(),
  routes: [
    { path: '/', redirect: '/review' },
    { path: '/media', component: () => import('./pages/MediaPage.vue') },
    { path: '/review', component: () => import('./pages/ReviewPage.vue') },
    { path: '/saved-items', component: () => import('./pages/SavedItemsPage.vue') },
    { path: '/settings', component: () => import('./pages/SettingsPage.vue') },
    { path: '/credits', component: () => import('./pages/CreditsPage.vue') },
    { path: '/donate', component: () => import('./pages/DonatePage.vue') },
    { path: '/setup', component: () => import('./pages/SetupPage.vue') },
  ],
  // `#/settings#ai` scrolls to the section with id "ai".
  scrollBehavior: (to) => (to.hash ? { el: to.hash, top: 16 } : undefined),
})
