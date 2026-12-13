// ////////////////////////////////////////////////////////////////////////////
// Created by Lira for Rogue Star December 2026: Mechanical Vore Preferences //
// ////////////////////////////////////////////////////////////////////////////

import { decodeHtmlEntities } from 'common/string';
import { useBackend } from '../backend';
import { Box, Icon, NoticeBox, Section, Stack, Table } from '../components';
import { Window } from '../layouts';
import RogueStarEye from '../../../public/Icons/Rogue Star/eye 1.png';

type PreferenceState = 0 | 1 | 'Unavailable';
type Settings = Record<string, number | string>;

type Data = {
  name: string;
  warnings: string[];
  pred: PreferenceState;
  prey: PreferenceState;
  spontaneous: {
    label: string;
    pred: PreferenceState;
    prey: PreferenceState;
  }[];
  vore: Settings;
  other: Settings;
};

const statusLabels = {
  0: { label: 'Disabled', icon: 'times', color: 'bad' },
  1: { label: 'Enabled', icon: 'check', color: 'good' },
  Unavailable: { label: 'Unavailable', icon: 'question', color: 'label' },
};

const PreferenceValue = ({ value }: { readonly value: number | string }) => {
  const status = statusLabels[value];
  return status ? (
    <Box as="span" color={status.color} nowrap>
      <Icon name={status.icon} mr={0.5} />
      {status.label}
    </Box>
  ) : (
    <Box as="span">{value}</Box>
  );
};

const SettingsSection = ({
  title,
  settings,
}: {
  readonly title: string;
  readonly settings: Settings;
}) => (
  <Section title={title}>
    <Table>
      {Object.entries(settings).map(([label, value]) => (
        <Table.Row key={label} className="RogueStar__memoryStripe">
          <Table.Cell px={0.5} py={0.3}>
            {label}
          </Table.Cell>
          <Table.Cell width="38%">
            <PreferenceValue value={value} />
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  </Section>
);

export const MechanicalVorePreferences = (_props, context) => {
  const { data } = useBackend<Data>(context);
  const settingsHeight = Object.keys(data.vore).length * 18;
  const warningHeight = data.warnings.length > 0 ? 32 : 0;
  return (
    <Window
      width={560}
      height={332 + settingsHeight + warningHeight}
      resizable
      title={`${decodeHtmlEntities(data.name)}'s Mechanical Preferences`}
      theme="nanotrasen rogue-star-window"
      statusIcon={
        <img
          className="TitleBar__statusIcon RogueStar__statusIcon"
          src={RogueStarEye}
          alt=""
        />
      }>
      <Window.Content fitted scrollable>
        <Box className="RogueStar" p={1.5}>
          {data.warnings.length > 0 && (
            <NoticeBox danger>{data.warnings.join(' · ')}</NoticeBox>
          )}
          <Section title="Spontaneous Vore">
            <Table>
              <Table.Row header>
                <Table.Cell px={0.5} verticalAlign="bottom">
                  Preference
                </Table.Cell>
                {(['pred', 'prey'] as const).map((role) => (
                  <Table.Cell key={role} width="29%" textAlign="center">
                    <Box mb={0.25}>{role === 'pred' ? 'Pred' : 'Prey'}</Box>
                    <PreferenceValue value={data[role]} />
                  </Table.Cell>
                ))}
              </Table.Row>
              {data.spontaneous.map((row) => (
                <Table.Row key={row.label} className="RogueStar__memoryStripe">
                  <Table.Cell px={0.5} py={0.4}>
                    {row.label}
                  </Table.Cell>
                  <Table.Cell textAlign="center">
                    <PreferenceValue value={row.pred} />
                  </Table.Cell>
                  <Table.Cell textAlign="center">
                    <PreferenceValue value={row.prey} />
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table>
          </Section>
          <Stack>
            <Stack.Item grow>
              <SettingsSection title="Vore Preferences" settings={data.vore} />
            </Stack.Item>
            <Stack.Item grow>
              <SettingsSection
                title="Other Preferences"
                settings={data.other}
              />
            </Stack.Item>
          </Stack>
        </Box>
      </Window.Content>
    </Window>
  );
};
