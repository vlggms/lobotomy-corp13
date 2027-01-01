// THIS IS A LOBOTOMYCORPORATION UI FILE

import { resolveAsset } from '../assets';
import { useBackend, useLocalState } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Tabs, Collapsible } from '../components';
import { Window } from '../layouts';

export const CargoConsoleOfficer = (props, context) => {
  const [tab, setTab] = useLocalState(context, 'tab', 1);
  const { act, data } = useBackend(context);
  const { TGUIHeader } = data;

  return (
    <Window title={TGUIHeader} width={850} height={600}>
      <Window.Content>
        <Tabs>
          <Tabs.Tab
            icon="list"
            lineHeight="23px"
            selected={tab === 1}
            onClick={() => setTab(1)}>
            Officer Specialization System
          </Tabs.Tab>
        </Tabs>
        {tab === 1 && <SpecialUpgrades />}
      </Window.Content>
    </Window>
  );
};

const SpecialUpgrades = (props, context) => {
  const { act, data } = useBackend(context);
  const { Upgrade_points, is_admin, TGUISubHeader } = data;

  return (
    <Section title={TGUISubHeader}>
      {is_admin === 1 && (
        <NoticeBox danger bold textAlign="center">
          !! Due to being adminned,
          your proximity and living checks are bypassed !!
        </NoticeBox>
      )}
      {is_admin === 1 && (
        <Box mt="0.5em" backgroundColor="purple">
          (ADMIN ONLY) Add/Subtract LOB points:
          <Button
            content={'-100'}
            color={'red'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: -100,
            })}
          />
          <Button
            content={'-10'}
            color={'red'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: -10,
            })}
          />
          <Button
            content={'-5'}
            color={'red'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: -5,
            })}
          />
          <Button
            content={'-1'}
            color={'red'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: -1,
            })}
          />
          <Button
            content={'+1'}
            color={'green'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: 1,
            })}
          />
          <Button
            content={'+5'}
            color={'green'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: 5,
            })}
          />
          <Button
            content={'+10'}
            color={'green'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: 10,
            })}
          />
          <Button
            content={'+100'}
            color={'green'}
            onClick={() => act('Change LOB Points', {
              LOB_amount: 100,
            })}
          />
        </Box>
      )}
      <LabeledList>
        <LabeledList.Item
          label="available LOB points"
          buttons={
            <Button
              content={'Switch style to UI'}
              color={'blue'}
              onClick={() => act('Switch Style')}
            />
          }
        >
          {Upgrade_points}
        </LabeledList.Item>
      </LabeledList>

      <Lvl1Upgrades />
      <Lvl2Upgrades />
    </Section>
  );
};

const Lvl1Upgrades = (props, context) => {
  const { act, data } = useBackend(context);
  const { Upgrade_points, lvl1_upgrades } = data;

  if (lvl1_upgrades.length < 1) {
    return;
  }

  return (
    <>
      <Box textColor="blue" mt="1em" fontSize="20px" nowrap>
        Available tier 1 Officer specializations:
      </Box>
      <LabeledList>
        {lvl1_upgrades.map(lvl1_upgrades => (
          <LabeledList.Item
            key={lvl1_upgrades.name}
            label={lvl1_upgrades.name}
            buttons={
              <>
                <Button
                  content={lvl1_upgrades.available === 1
                    ? 'Purchase the upgrade for '
                    + lvl1_upgrades.cost
                    + ' LOB points'
                    : 'UPGRADE PURCHASED'}
                  color={Upgrade_points >= lvl1_upgrades.cost
                    && lvl1_upgrades.available === 1
                    ? 'green'
                    : 'red'}
                  onClick={() => act('Buy Upgrade', {
                    selected_upgrade: lvl1_upgrades.ref,
                  })} />
                <Button
                  content={"Info"}
                  color={"blue"}
                  onClick={() => act('Info', {
                    selected_upgrade: lvl1_upgrades.ref,
                  })} />
              </>
            } />
        ))}
      </LabeledList>
    </>
  );
};

const Lvl2Upgrades = (props, context) => {
  const { act, data } = useBackend(context);
  const { Upgrade_points, lvl2_upgrades } = data;

  if (lvl2_upgrades.length < 1) {
    return;
  }

  return (
    <>
      <Box textColor="blue" mt="1em" fontSize="20px" nowrap>
        Available tier 2 Officer specializations:
      </Box>
      <LabeledList>
        {lvl2_upgrades.map(lvl2_upgrades => (
          <LabeledList.Item
            key={lvl2_upgrades.name}
            label={lvl2_upgrades.name}
            buttons={
              <>
                <Button
                  content={lvl2_upgrades.available === 1
                    ? 'Purchase the upgrade for '
                    + lvl2_upgrades.cost
                    + ' LOB points'
                    : 'UPGRADE PURCHASED'}
                  color={Upgrade_points >= lvl2_upgrades.cost
                    && lvl2_upgrades.available === 1
                    ? 'green'
                    : 'red'}
                  onClick={() => act('Buy Upgrade', {
                    selected_upgrade: lvl2_upgrades.ref,
                  })} />
                <Button
                  content={"Info"}
                  color={"blue"}
                  onClick={() => act('Info', {
                    selected_upgrade: lvl2_upgrades.ref,
                  })} />
              </>
            } />
        ))}
      </LabeledList>
    </>
  );
};
