// Initialize Bootstrap components when Turbo loads/renders pages
// This ensures dropdowns and other Bootstrap JS components work after navigation

function initializeBootstrap() {
  // Initialize all dropdowns
  const dropdownElementList = document.querySelectorAll('[data-bs-toggle="dropdown"]');
  const dropdownList = [...dropdownElementList].map(dropdownToggleEl => {
    return new bootstrap.Dropdown(dropdownToggleEl);
  });
  
  // Initialize all tooltips if any
  const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
  const tooltipList = [...tooltipTriggerList].map(tooltipTriggerEl => {
    return new bootstrap.Tooltip(tooltipTriggerEl);
  });
  
  // Initialize all popovers if any
  const popoverTriggerList = document.querySelectorAll('[data-bs-toggle="popover"]');
  const popoverList = [...popoverTriggerList].map(popoverTriggerEl => {
    return new bootstrap.Popover(popoverTriggerEl);
  });
}

// Run on initial page load
document.addEventListener('DOMContentLoaded', initializeBootstrap);

// Run after Turbo navigation
document.addEventListener('turbo:load', initializeBootstrap);
document.addEventListener('turbo:render', initializeBootstrap);

// Also run after Turbo frame updates
document.addEventListener('turbo:frame-load', initializeBootstrap);
