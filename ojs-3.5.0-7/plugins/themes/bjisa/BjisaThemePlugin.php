<?php

/**
 * @file plugins/themes/bjisa/BjisaThemePlugin.php
 *
 * Child theme for Balthy Journal of Intelligent Systems and Applications (BJISA)
 * published by Varasiddhi Academic Press.
 */

namespace APP\plugins\themes\bjisa;

use PKP\components\forms\FormComponent;
use PKP\plugins\Hook;
use PKP\plugins\ThemePlugin;
use PKP\template\PKPTemplateManager;

class BjisaThemePlugin extends ThemePlugin
{
    public function init(): void
    {
        $this->setParent('defaultthemeplugin');
        $this->addStyle('bjisa', 'styles/bjisa.css?v=3.2.0', [
            'priority' => PKPTemplateManager::STYLE_SEQUENCE_LAST,
        ]);
        $this->addScript('bjisa-forms', 'js/bjisa-forms.js?v=3.2.0', [
            'priority' => PKPTemplateManager::STYLE_SEQUENCE_LAST,
        ]);
        $this->addStyle('bjisa-backend', 'styles/bjisa-backend.css?v=3.2.1', [
            'contexts' => ['backend'],
            'priority' => PKPTemplateManager::STYLE_SEQUENCE_LAST,
        ]);

        // Privacy Consent is already collected during registration; remove the duplicate
        // checkbox from the Make a Submission start form in an upgrade-safe way.
        Hook::add('Form::config::before', function (string $hookName, mixed $form): bool {
            if ($form instanceof FormComponent && $form->id === 'startSubmission') {
                $form->removeField('privacyConsent');
            }
            return Hook::CONTINUE;
        });
    }

    public function getDisplayName(): string
    {
        return __('plugins.themes.bjisa.name');
    }

    public function getDescription(): string
    {
        return __('plugins.themes.bjisa.description');
    }
}
