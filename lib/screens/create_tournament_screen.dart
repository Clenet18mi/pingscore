import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tournament_provider.dart';
import '../models/tournament.dart';

class CreateTournamentScreen extends StatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  State<CreateTournamentScreen> createState() => _CreateTournamentScreenState();
}

class _CreateTournamentScreenState extends State<CreateTournamentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  TournamentType _selectedType = TournamentType.roundRobin;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _createTournament() async {
    if (!_formKey.currentState!.validate()) return;

    final tournament = Tournament(
      name: _nameController.text,
      startDate: _startDate,
      endDate: _endDate,
      players: [],
      matches: [],
      type: _selectedType,
    );

    try {
      await context.read<TournamentProvider>().createTournament(tournament);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tournoi créé avec succès')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau tournoi'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom du tournoi',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.sports_tennis),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un nom';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Date de début'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_startDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, true),
            ),
            ListTile(
              title: const Text('Date de fin'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_endDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, false),
            ),
            const SizedBox(height: 16),
            const Text('Type de tournoi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            RadioListTile<TournamentType>(
              title: const Text('Round Robin'),
              value: TournamentType.roundRobin,
              groupValue: _selectedType,
              onChanged: (value) => setState(() => _selectedType = value!),
            ),
            RadioListTile<TournamentType>(
              title: const Text('Élimination simple'),
              value: TournamentType.singleElimination,
              groupValue: _selectedType,
              onChanged: (value) => setState(() => _selectedType = value!),
            ),
            RadioListTile<TournamentType>(
              title: const Text('Double élimination'),
              value: TournamentType.doubleElimination,
              groupValue: _selectedType,
              onChanged: (value) => setState(() => _selectedType = value!),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _createTournament,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Créer le tournoi', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
