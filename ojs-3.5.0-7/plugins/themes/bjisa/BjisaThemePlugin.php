<?php

/**
 * @file plugins/themes/bjisa/BjisaThemePlugin.php
 *
 * Child theme for Balthy Journal of Intelligent Systems and Applications (BJISA)
 * published by Varasiddhi Vinayaka Academic Press.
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

        // Clean up submission forms in an upgrade-safe way:
        // 1. Privacy Consent is already collected during registration.
        // 2. Simplify Add Contributor: remove Preferred Public Name, Homepage URL & Bio Statement,
        //    and default Contributor's Role (Author) & Publication Lists (true) silently.
        Hook::add('Form::config::before', function (string $hookName, mixed $form): bool {
            if (!$form instanceof FormComponent) {
                return Hook::CONTINUE;
            }
            if ($form->id === 'startSubmission') {
                $form->removeField('privacyConsent');
            } elseif ($form->id === 'contributor') {
                $form->removeField('preferredPublicName');
                $form->removeField('url');
                $form->removeField('biography');

                $roleField = $form->getField('userGroupId');
                if ($roleField !== null && isset($roleField->value)) {
                    $form->addHiddenField('userGroupId', $roleField->value);
                    $form->removeField('userGroupId');
                }

                $browseField = $form->getField('includeInBrowse');
                if ($browseField !== null) {
                    $form->addHiddenField('includeInBrowse', true);
                    $form->removeField('includeInBrowse');
                }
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
