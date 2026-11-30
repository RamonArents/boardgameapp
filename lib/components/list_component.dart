import 'package:boardgame_database/components/search_component.dart';
import 'package:boardgame_database/data/notifiers.dart';
import 'package:boardgame_database/pages/add_edit_page.dart';
import 'package:boardgame_database/pages/delete_popup.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListComponent extends StatefulWidget {
  const ListComponent({super.key});

  @override
  State<ListComponent> createState() => _ListComponentState();
}

class _ListComponentState extends State<ListComponent> {
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<BoardgameProvider>(
      builder: (context, boardgameProvider, child) {
        final boardgames = boardgameProvider.boardgames;

        final filteredBoardgames = boardgames.where((boardgame) {
          return boardgame.name.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
        }).toList();

        return ValueListenableBuilder<bool>(
          valueListenable: isDarkModeNotifier,
          builder: (context, isDarkMode, child) {
            final backgroundColor = isDarkMode
                ? Colors.white
                : const Color(0xFF303030);

            final textColor = isDarkMode ? Colors.black : Colors.white;

            return Column(
              children: [
                SearchComponent(
                  onChanged: (value) {
                    // Set search value
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredBoardgames.length,
                    itemBuilder: (context, index) {
                      final boardgame = filteredBoardgames[index];

                      return Container(
                        height: 80,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          border: const Border(
                            bottom: BorderSide(color: Colors.black, width: 0.3),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                boardgame.name,
                                style: TextStyle(color: textColor),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: isDarkMode
                                    ? Colors.grey
                                    : Colors.grey[350],
                              ),
                              tooltip: 'Bewerken',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddEditPage(
                                      isEdit: true,
                                      id: boardgame.id,
                                      name: boardgame.name,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outlined,
                                color: Colors.red[600],
                              ),
                              tooltip: 'Verwijderen',
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) {
                                    return DeletePopup(
                                      id: boardgame.id,
                                      name: boardgame.name,
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
