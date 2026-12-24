// THIS IS A LOBOTOMYCORPORATION UI FILE

import { resolveAsset } from '../assets';
import { useBackend, useLocalState } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Tabs, Collapsible } from '../components';
import { Window } from '../layouts';

export const CargoConsoleFacility= (props, context) => {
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
            Facility Upgrade System
          </Tabs.Tab>
        </Tabs>
        {tab === 1 && <FacilityUpgrades />}
      </Window.Content>
    </Window>
  );
};

const FacilityUpgrades = (props, context) => {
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

      <AbnormalityUpgrades />
    </Section>
  );
};

const AbnormalityUpgrades = (props, context) => {
  const { act, data } = useBackend(context);
  const { Upgrade_points, abnormality_upgrades } = data;

  if (abnormality_upgrades.length < 1) {
    return;
  }

  return (
    <>
      <Box textColor="blue" mt="1em" fontSize="20px" nowrap>
        Available facility upgrades:
      </Box>
      <LabeledList>
        {abnormality_upgrades.map(abnormality_upgrades => (
          <LabeledList.Item
            key={abnormality_upgrades.name}
            label={abnormality_upgrades.name}
            buttons={
              <>
                <Button
                  content={abnormality_upgrades.available === 1
                    ? 'Purchase the upgrade for '
                    + abnormality_upgrades.cost
                    + ' LOB points'
                    : 'UPGRADE PURCHASED'}
                  color={Upgrade_points >= abnormality_upgrades.cost
                    && abnormality_upgrades.available === 1
                    ? 'green'
                    : 'red'}
                  onClick={() => act('Buy Upgrade', {
                    selected_upgrade: abnormality_upgrades.ref,
                  })} />
                <Button
                  content={"Info"}
                  color={"blue"}
                  onClick={() => act('Info', {
                    selected_upgrade: abnormality_upgrades.ref,
                  })} />
              </>
            } />
        ))}
      </LabeledList>
    </>
  );
};
