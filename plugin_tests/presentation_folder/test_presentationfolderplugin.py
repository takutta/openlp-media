# -*- coding: utf-8 -*-

##########################################################################
# OpenLP - Open Source Lyrics Projection                                 #
# ---------------------------------------------------------------------- #
# Copyright (c) 2008 OpenLP Developers                                   #
# ---------------------------------------------------------------------- #
# This program is free software: you can redistribute it and/or modify   #
# it under the terms of the GNU General Public License as published by   #
# the Free Software Foundation, either version 3 of the License, or      #
# (at your option) any later version.                                    #
#                                                                        #
# This program is distributed in the hope that it will be useful,        #
# but WITHOUT ANY WARRANTY; without even the implied warranty of         #
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the          #
# GNU General Public License for more details.                           #
#                                                                        #
# You should have received a copy of the GNU General Public License      #
# along with this program.  If not, see <https://www.gnu.org/licenses/>. #
##########################################################################
"""
Test the presentation folder plugin
"""
from pathlib import Path
from unittest.mock import MagicMock, patch

from openlp.core.common.enum import PluginStatus
from openlp.core.common.registry import Registry
from openlp.core.common.settings import Settings
from openlp.plugins.presentation_folder.presentation_folder_plugin import PresentationFolderPlugin


def test_plugin_registers_itself(state, settings, temp_folder):
    """The plugin can be found under the names the State and the service manager use, and finds the controllers"""
    with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.AppLocation.get_section_data_path',
               side_effect=lambda section: Path(temp_folder) / section):
        plugin = PresentationFolderPlugin()

    assert plugin.name == 'presentation_folder'
    assert Registry().get('presentation_folder_plugin') is plugin
    assert plugin.status == PluginStatus.Inactive
    assert 'Pdf' in plugin.controllers
    assert plugin.check_pre_conditions() is True


def test_controllers_use_plugin_data_folder(state, settings, temp_folder):
    """The thumbnails are kept where the core looks for them when a service file is opened"""
    with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.AppLocation.get_section_data_path',
               side_effect=lambda section: Path(temp_folder) / section):
        plugin = PresentationFolderPlugin()

    controller = plugin.controllers['Pdf']
    assert controller.thumbnail_folder == Path(temp_folder) / 'presentation_folder' / 'thumbnails'
    assert controller.temp_folder == Path(temp_folder) / 'presentation_folder' / 'Pdf'
    assert controller.thumbnail_folder.is_dir()


def test_plugin_adds_its_own_default_settings(state, settings, temp_folder):
    """The plugin does not need its status in the default settings of the core"""
    Settings.__default_settings__.pop('presentation_folder/status', None)

    with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.AppLocation.get_section_data_path',
               side_effect=lambda section: Path(temp_folder) / section):
        plugin = PresentationFolderPlugin()

    assert Settings.__default_settings__['presentation_folder/status'] == PluginStatus.Inactive
    assert plugin.status == PluginStatus.Inactive


def test_powerpoint_is_checked_once_and_gets_its_com_name(state, settings, temp_folder):
    """PowerPoint is checked only by the Presentation plugin, and the COM name its check finds is used to start it"""
    with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.AppLocation.get_section_data_path',
               side_effect=lambda section: Path(temp_folder) / section):
        plugin = PresentationFolderPlugin()
        other = MagicMock(com_obj_name=None)
        other.is_available.side_effect = lambda: setattr(other, 'com_obj_name', 'PowerPoint.Application') or True
        presentations = MagicMock(controllers={'Powerpoint': other})
        controller = MagicMock(com_obj_name=None)
        controller.name = 'Powerpoint'
        with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.PluginManager.get_plugin_by_name',
                   return_value=presentations):
            plugin.register_controller(controller)

    assert controller.check_available() is True
    assert controller.com_obj_name == 'PowerPoint.Application'
    other.is_available.assert_called_once_with()


def test_initialise_does_not_start_powerpoint(state, settings, temp_folder):
    """PowerPoint is started when a presentation is opened, not when OpenLP starts"""
    with patch('openlp.plugins.presentation_folder.presentation_folder_plugin.AppLocation.get_section_data_path',
               side_effect=lambda section: Path(temp_folder) / section):
        plugin = PresentationFolderPlugin()
    powerpoint = MagicMock()
    powerpoint.name = 'Powerpoint'
    impress = MagicMock()
    impress.name = 'Impress'
    plugin.controllers = {'Powerpoint': powerpoint, 'Impress': impress}
    plugin.media_item = MagicMock()

    with patch('openlp.core.lib.plugin.Plugin.initialise'):
        plugin.initialise()

    powerpoint.start_process.assert_not_called()
    impress.start_process.assert_called_once_with()


def test_about_text():
    """The about text is not empty"""
    assert PresentationFolderPlugin.about()
